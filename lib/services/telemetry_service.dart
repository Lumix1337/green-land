import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/telemetry_model.dart';
import '../models/historical_point.dart';
import 'supabase_service.dart';
import 'error_handler_service.dart';

class TelemetryService {
  final SupabaseService _supabaseService;
  final ErrorHandlerService _errorHandler = ErrorHandlerService();

  TelemetryModel _latestTelemetry = TelemetryModel.initial();
  bool _isOffline = false;
  DateTime _lastTelemetryReceivedAt = DateTime.now();

  final StreamController<TelemetryModel> _telemetryStreamController =
      StreamController<TelemetryModel>.broadcast();
  final StreamController<bool> _stalenessStreamController =
      StreamController<bool>.broadcast();

  RealtimeChannel? _realtimeChannel;
  Timer? _stalenessWatchdog;
  Timer? _connectivityHeartbeat;
  Timer? _mockTicker;
  bool _manualOfflineOverride = false;
  int _subscriptionGeneration = 0;

  TelemetryModel get latestTelemetry => _latestTelemetry;
  bool get isOffline => _isOffline;
  DateTime get lastReceivedAt => _lastTelemetryReceivedAt;
  Stream<TelemetryModel> get onTelemetryUpdated =>
      _telemetryStreamController.stream;
  Stream<bool> get onStalenessChanged => _stalenessStreamController.stream;

  TelemetryService({SupabaseService? supabaseService})
      : _supabaseService = supabaseService ?? SupabaseService() {
    _startStalenessWatchdog();
  }

  /// Start Realtime subscription on 'telemetry' table (M2)
  void startRealtimeSubscription() {
    final client = _supabaseService.client;

    if (client != null && !_supabaseService.isMockMode) {
      stopRealtimeSubscription();
      final greenhouseId = _supabaseService.activeGreenhouseId;
      final generation = _subscriptionGeneration;
      fetchLatest();
      _startConnectivityHeartbeat();
      _errorHandler.safeRunSync(() {
        _realtimeChannel = client
            .channel('public:telemetry_${greenhouseId}_$generation')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'telemetry',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'greenhouse_id',
                value: greenhouseId,
              ),
              callback: (payload) {
                if (generation != _subscriptionGeneration ||
                    _manualOfflineOverride ||
                    payload.newRecord['greenhouse_id'] != greenhouseId) return;
                _acceptReading(TelemetryModel.fromJson(payload.newRecord));
              },
            )
            .subscribe((status, [error]) {
          if (generation != _subscriptionGeneration || _manualOfflineOverride)
            return;
          if (status == RealtimeSubscribeStatus.subscribed) {
            fetchLatest();
          } else if (status == RealtimeSubscribeStatus.channelError ||
              status == RealtimeSubscribeStatus.timedOut) {
            _isOffline = true;
            _stalenessStreamController.add(true);
          }
        });
        debugPrint(
            '🌿 [TelemetryService] Subscribed to Supabase Realtime telemetry channel');
      }, contextMessage: 'Supabase Realtime subscription');
    } else {
      // Start fallback simulated telemetry stream (updates every 15s)
      _startMockTelemetryTicker();
    }
  }

  /// Fetch latest telemetry row from Supabase for the active greenhouse (M2)
  Future<void> fetchLatest() async {
    final client = _supabaseService.client;
    if (client == null || _supabaseService.isMockMode) return;
    final generation = _subscriptionGeneration;
    try {
      final List<dynamic> data = await client
          .from('telemetry')
          .select()
          .eq('greenhouse_id', _supabaseService.activeGreenhouseId)
          .order('timestamp', ascending: false)
          .limit(1)
          .timeout(const Duration(seconds: 5));
      if (_manualOfflineOverride || generation != _subscriptionGeneration)
        return;
      if (_isOffline) {
        _isOffline = false;
        _stalenessStreamController.add(false);
      }
      if (data.isNotEmpty) {
        _acceptReading(
            TelemetryModel.fromJson(Map<String, dynamic>.from(data.first)));
      }
    } catch (e) {
      if (generation != _subscriptionGeneration) return;
      debugPrint('⚠️ [TelemetryService] fetchLatest failed: $e');
      if (!_isOffline) {
        _isOffline = true;
        _stalenessStreamController.add(true);
      }
    }
  }

  void _acceptReading(TelemetryModel telemetry) {
    if (_latestTelemetry.id != null &&
        telemetry.timestamp.isBefore(_latestTelemetry.timestamp)) return;
    _updateTelemetry(telemetry);
  }

  void _updateTelemetry(TelemetryModel telemetry) {
    _latestTelemetry = telemetry;
    _lastTelemetryReceivedAt = DateTime.now();
    if (_isOffline && !_manualOfflineOverride) {
      _isOffline = false;
      _stalenessStreamController.add(false);
    }
    _telemetryStreamController.add(telemetry);
  }

  /// Manually inject telemetry (for tests and immediate physics feedback from actuators)
  void setTelemetry(TelemetryModel telemetry) {
    _updateTelemetry(telemetry);
  }

  /// Fetch historical telemetry points for 24 hours or 7 days (M6)
  Future<List<HistoricalTelemetryPoint>> fetchHistory(
      {required int days}) async {
    final client = _supabaseService.client;

    if (client != null && !_supabaseService.isMockMode) {
      final now = DateTime.now().toUtc();
      final greenhouseId = _supabaseService.activeGreenhouseId;
      final generation = _subscriptionGeneration;
      // Read the lowest soil moisture in each interval so dense live streams do not
      // crowd out older days under the PostgREST response row limit.
      final interval = Duration(hours: days == 7 ? 24 : 4);
      final buckets = days == 7 ? 7 : 6;
      final rows = await _errorHandler.safeRun<List<Map<String, dynamic>?>>(
        () => Future.wait([
          for (var bucket = buckets; bucket > 0; bucket--)
            client
                .from('telemetry')
                .select()
                .eq('greenhouse_id', greenhouseId)
                .gte('timestamp',
                    now.subtract(interval * bucket).toIso8601String())
                .lt('timestamp',
                    now.subtract(interval * (bucket - 1)).toIso8601String())
                .order('soil_moisture', ascending: true)
                .order('timestamp', ascending: false)
                .limit(1)
                .maybeSingle()
                .timeout(const Duration(seconds: 5)),
        ]),
        contextMessage: 'Read greenhouse history',
      );
      if (generation != _subscriptionGeneration || rows == null) return [];
      return rows
          .whereType<Map<String, dynamic>>()
          .map(HistoricalTelemetryPoint.fromJson)
          .toList();
    }

    // Return realistic seed historical data if offline or empty
    return days == 7
        ? HistoricalTelemetryPoint.generate7DaysMock()
        : HistoricalTelemetryPoint.generate24HoursMock();
  }

  void _startConnectivityHeartbeat() {
    _connectivityHeartbeat?.cancel();
    _connectivityHeartbeat = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!_manualOfflineOverride && _isOffline) unawaited(fetchLatest());
    });
  }

  /// Watchdog checking if mock telemetry stopped (Scenario 5: Kill simulator stress test)
  void _startStalenessWatchdog() {
    _stalenessWatchdog = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_supabaseService.isMockMode) return;
      final secondsSinceLast =
          DateTime.now().difference(_lastTelemetryReceivedAt).inSeconds;
      if (secondsSinceLast > 30 && !_isOffline) {
        _isOffline = true;
        _stalenessStreamController.add(true);
        debugPrint(
            '⚠️ [TelemetryService] No telemetry for ${secondsSinceLast}s. Greenhouse offline flagged.');
      } else if (secondsSinceLast <= 30 &&
          _isOffline &&
          !_manualOfflineOverride) {
        _isOffline = false;
        _stalenessStreamController.add(false);
      }
    });
  }

  /// Simulates 15-second telemetry arrivals when offline or in standalone demo
  void _startMockTelemetryTicker() {
    _mockTicker?.cancel();
    _mockTicker = Timer.periodic(const Duration(seconds: 15), (_) {
      if (_isOffline) return;

      final rand = Random();
      final tempDelta = (rand.nextDouble() - 0.5) * 0.3;
      final humDelta = (rand.nextDouble() - 0.5) * 0.6;
      const soilDelta = -0.15; // natural dry-down

      final updated = _latestTelemetry.copyWith(
        airTemp: double.parse((_latestTelemetry.airTemp + tempDelta)
            .clamp(16.0, 36.0)
            .toStringAsFixed(1)),
        airHumidity: double.parse((_latestTelemetry.airHumidity + humDelta)
            .clamp(35.0, 90.0)
            .toStringAsFixed(1)),
        soilMoisture: double.parse((_latestTelemetry.soilMoisture + soilDelta)
            .clamp(18.0, 85.0)
            .toStringAsFixed(1)),
        timestamp: DateTime.now(),
      );

      _updateTelemetry(updated);
    });
  }

  /// Toggle manual offline stress test for presentation (M8)
  void setOfflineStressTest(bool offline) {
    _manualOfflineOverride = offline;
    _isOffline = offline;
    if (offline) {
      _lastTelemetryReceivedAt =
          DateTime.now().subtract(const Duration(seconds: 45));
    } else {
      _lastTelemetryReceivedAt = DateTime.now();
      fetchLatest();
    }
    _stalenessStreamController.add(offline);
  }

  void stopRealtimeSubscription() {
    _subscriptionGeneration++;
    final channel = _realtimeChannel;
    if (channel != null) {
      unawaited(_supabaseService.client?.removeChannel(channel) ??
          channel.unsubscribe());
    }
    _realtimeChannel = null;
    _latestTelemetry = TelemetryModel.initial();
    _manualOfflineOverride = false;
    _isOffline = false;
    _connectivityHeartbeat?.cancel();
    _connectivityHeartbeat = null;
  }

  void dispose() {
    stopRealtimeSubscription();
    _stalenessWatchdog?.cancel();
    _connectivityHeartbeat?.cancel();
    _mockTicker?.cancel();
    _telemetryStreamController.close();
    _stalenessStreamController.close();
  }
}
