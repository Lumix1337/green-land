import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'error_handler_service.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  bool _isInitialized = false;
  bool _isMockMode = true;
  bool _isConfigured = false;
  String _activeGreenhouseId = 'gh_erlan_01';

  final StreamController<bool> _connectivityStream =
      StreamController<bool>.broadcast();

  bool get isInitialized => _isInitialized;
  bool get isConfigured => _isConfigured;
  bool get isMockMode => _isMockMode;
  String get activeGreenhouseId => _activeGreenhouseId;
  Stream<bool> get onConnectivityChanged => _connectivityStream.stream;

  void setActiveGreenhouseId(String id) {
    _activeGreenhouseId = id;
  }

  /// Initialize supabase_flutter with fail-safe error handling (M8 compliance)
  Future<bool> initialize({
    String? url,
    String? anonKey,
    bool forceMock = false,
  }) async {
    if (forceMock) {
      _isConfigured = false;
      _isMockMode = true;
      _isInitialized = true;
      debugPrint(
          '🌿 [SupabaseService] Initialized in Mock / Offline Resilience Mode');
      return true;
    }

    final supabaseUrl = url?.trim() ?? '';
    final supabaseKey = anonKey?.trim() ?? '';
    _isConfigured = supabaseUrl.isNotEmpty || supabaseKey.isNotEmpty;
    if (!_isConfigured) {
      _isMockMode = true;
      _isInitialized = true;
      _connectivityStream.add(true);
      return true;
    }
    if (supabaseUrl.isEmpty || !_isPublicKey(supabaseKey)) return false;

    final result = await ErrorHandlerService().safeRun<bool>(() async {
      await Supabase.initialize(
        url: supabaseUrl,
        publishableKey: supabaseKey,
        realtimeClientOptions: const RealtimeClientOptions(
          eventsPerSecond: 10,
        ),
      );
      _isInitialized = true;
      _isMockMode = false;
      _connectivityStream.add(true);
      debugPrint(
          '🌿 [SupabaseService] Supabase client initialized successfully at $supabaseUrl');
      return true;
    }, contextMessage: 'Supabase.initialize', fallbackValue: false);

    if (result != true) {
      // Graceful fallback to offline/mock mode for demo reliability
      _isInitialized = true;
      _isMockMode = true;
      _connectivityStream.add(false);
      debugPrint(
          '🛡️ [SupabaseService] Fallback to Mock/Offline mode active. App operational.');
      return false;
    }

    return true;
  }

  bool _isPublicKey(String key) {
    if (key.startsWith('sb_publishable_')) return true;
    final parts = key.split('.');
    if (parts.length != 3) return false;
    try {
      final payload = jsonDecode(
          utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      return payload is Map && payload['role'] == 'anon';
    } on FormatException {
      return false;
    }
  }

  SupabaseClient? get client {
    if (!_isInitialized || _isMockMode) {
      return null;
    }
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  void reportConnectivity(bool isConnected) {
    _connectivityStream.add(isConnected);
  }

  void dispose() {
    _connectivityStream.close();
  }
}
