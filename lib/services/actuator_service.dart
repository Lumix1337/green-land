import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/actuator_model.dart';
import 'supabase_service.dart';
import 'error_handler_service.dart';

class CommandResult {
  final bool isSuccess;
  final double latencySeconds;
  final ActuatorModel updatedActuators;
  final String? errorMessage;

  CommandResult({
    required this.isSuccess,
    required this.latencySeconds,
    required this.updatedActuators,
    this.errorMessage,
  });
}

class ActuatorService {
  final SupabaseService _supabaseService;
  final ErrorHandlerService _errorHandler = ErrorHandlerService();

  ActuatorModel _actuators = ActuatorModel.initial();
  double _lastLatencySeconds = 0.8;

  final StreamController<ActuatorModel> _actuatorStreamController =
      StreamController<ActuatorModel>.broadcast();
  final StreamController<double> _latencyStreamController =
      StreamController<double>.broadcast();

  RealtimeChannel? _actuatorChannel;
  int _subscriptionGeneration = 0;

  static const _deviceNames = {
    'irrigation',
    'ventilation',
    'heater',
    'lighting'
  };

  ActuatorModel get actuators => _actuators;
  double get lastLatencySeconds => _lastLatencySeconds;
  Stream<ActuatorModel> get onActuatorsUpdated =>
      _actuatorStreamController.stream;
  Stream<double> get onLatencyMeasured => _latencyStreamController.stream;

  ActuatorService({SupabaseService? supabaseService})
      : _supabaseService = supabaseService ?? SupabaseService();

  /// Start Realtime subscription on 'actuators' table
  void startRealtimeSubscription() {
    final client = _supabaseService.client;
    if (client != null && !_supabaseService.isMockMode) {
      stopRealtimeSubscription();
      final greenhouseId = _supabaseService.activeGreenhouseId;
      final generation = _subscriptionGeneration;
      fetchCurrentState();
      _errorHandler.safeRunSync(() {
        _actuatorChannel = client
            .channel('public:actuators_${greenhouseId}_$generation')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'actuators',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'greenhouse_id',
                value: greenhouseId,
              ),
              callback: (payload) {
                if (generation != _subscriptionGeneration ||
                    payload.newRecord['greenhouse_id'] != greenhouseId) return;
                _acceptConfirmedState(
                    ActuatorModel.fromJson(payload.newRecord));
              },
            )
            .subscribe((status, [error]) {
          if (status == RealtimeSubscribeStatus.subscribed &&
              generation == _subscriptionGeneration) {
            fetchCurrentState();
          }
        });
        debugPrint(
            '🌿 [ActuatorService] Subscribed to Supabase Realtime actuators table');
      }, contextMessage: 'Actuators Realtime subscription');
    }
  }

  /// Fetch current actuator states from Supabase for the active greenhouse (M3)
  Future<void> fetchCurrentState() async {
    final client = _supabaseService.client;
    if (client == null || _supabaseService.isMockMode) return;
    final generation = _subscriptionGeneration;
    final greenhouseId = _supabaseService.activeGreenhouseId;
    await _errorHandler.safeRun<void>(() async {
      final row = await client
          .from('actuators')
          .select()
          .eq('greenhouse_id', greenhouseId)
          .maybeSingle()
          .timeout(const Duration(seconds: 5));
      if (row != null && generation == _subscriptionGeneration) {
        _acceptConfirmedState(ActuatorModel.fromJson(row));
      }
    }, contextMessage: 'fetchCurrentState actuators');
  }

  void _acceptConfirmedState(ActuatorModel confirmed) {
    if (_actuators.greenhouseId == confirmed.greenhouseId &&
        confirmed.updatedAt.isBefore(_actuators.updatedAt)) return;
    _actuators = confirmed;
    _actuatorStreamController.add(confirmed);
  }

  void stopRealtimeSubscription() {
    _subscriptionGeneration++;
    final channel = _actuatorChannel;
    if (channel != null) {
      unawaited(_supabaseService.client?.removeChannel(channel) ??
          channel.unsubscribe());
    }
    _actuatorChannel = null;
    _actuators = ActuatorModel.initial();
  }

  Future<CommandResult> setActuatorState({
    required String name,
    required bool value,
  }) async {
    if (!_deviceNames.contains(name)) {
      return _failure('Unknown device.');
    }
    return _writeState({name: value});
  }

  Future<CommandResult> turnOffAll() =>
      _writeState({for (final name in _deviceNames) name: false});

  CommandResult _failure(String error) => CommandResult(
        isSuccess: false,
        latencySeconds: _lastLatencySeconds,
        updatedActuators: _actuators,
        errorMessage: error,
      );

  Future<CommandResult> _writeState(Map<String, bool> changes) async {
    final client = _supabaseService.client;
    final greenhouseId = _supabaseService.activeGreenhouseId;
    final generation = _subscriptionGeneration;
    final stopwatch = Stopwatch()..start();
    ActuatorModel confirmed;
    if (client != null) {
      try {
        final row = await client
            .from('actuators')
            .update({
              ...changes,
              'updated_at': DateTime.now().toUtc().toIso8601String()
            })
            .eq('greenhouse_id', greenhouseId)
            .select()
            .single()
            .timeout(const Duration(seconds: 5));
        confirmed = ActuatorModel.fromJson(row);
      } on TimeoutException {
        if (generation == _subscriptionGeneration)
          unawaited(fetchCurrentState());
        return _failure('No confirmation within 5 seconds.');
      } catch (_) {
        return _failure('Could not confirm the command.');
      }
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      confirmed = _actuators.copyWith(
        irrigation: changes['irrigation'],
        ventilation: changes['ventilation'],
        heater: changes['heater'],
        lighting: changes['lighting'],
        updatedAt: DateTime.now(),
      );
    }
    if (generation != _subscriptionGeneration) {
      return _failure('The active greenhouse changed.');
    }
    stopwatch.stop();
    _lastLatencySeconds =
        stopwatch.elapsedMicroseconds / Duration.microsecondsPerSecond;
    _latencyStreamController.add(_lastLatencySeconds);
    _acceptConfirmedState(confirmed);
    return CommandResult(
      isSuccess: true,
      latencySeconds: _lastLatencySeconds,
      updatedActuators: _actuators,
    );
  }

  void dispose() {
    stopRealtimeSubscription();
    _actuatorStreamController.close();
    _latencyStreamController.close();
  }
}
