import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:green_land/models/actuator_model.dart';
import 'package:green_land/services/actuator_service.dart';
import 'package:green_land/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _TestSupabase implements SupabaseService {
  @override
  final SupabaseClient client;
  @override
  final String activeGreenhouseId = 'test-greenhouse';

  _TestSupabase(this.client);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('A live device switch changes only after a confirmed database write',
      () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    var allowWrite = false;
    server.listen((request) async {
      final body = jsonDecode(await utf8.decoder.bind(request).join()) as Map;
      request.response.headers.contentType = ContentType.json;
      if (!allowWrite) {
        request.response.statusCode = HttpStatus.forbidden;
        request.response.write(jsonEncode({'message': 'Write denied'}));
      } else {
        request.response.write(jsonEncode({
          'id': 'controller-row',
          'greenhouse_id': 'test-greenhouse',
          'irrigation': body['irrigation'],
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        }));
      }
      await request.response.close();
    });
    final client =
        SupabaseClient('http://127.0.0.1:${server.port}', 'test-key');
    final service = ActuatorService(supabaseService: _TestSupabase(client));
    addTearDown(() async {
      service.dispose();
      await client.dispose();
      await server.close(force: true);
    });

    final rejected =
        await service.setActuatorState(name: 'irrigation', value: true);
    expect(rejected.isSuccess, isFalse);
    expect(service.actuators.irrigation, isFalse);

    allowWrite = true;
    final pending = service.setActuatorState(name: 'irrigation', value: true);
    expect(service.actuators.irrigation, isFalse);
    expect((await pending).isSuccess, isTrue);
    expect(service.actuators.irrigation, isTrue);
  });

  group('ActuatorService Tests (Module M3 Remote Actuators & Latency < 5s)',
      () {
    late ActuatorService actuatorService;

    setUp(() {
      actuatorService = ActuatorService();
    });

    tearDown(() {
      actuatorService.dispose();
    });

    test('Initial actuator state has all devices turned off', () {
      expect(actuatorService.actuators.irrigation, isFalse);
      expect(actuatorService.actuators.ventilation, isFalse);
      expect(actuatorService.actuators.heater, isFalse);
      expect(actuatorService.actuators.lighting, isFalse);
      expect(actuatorService.actuators.isAnyActive, isFalse);
    });

    test('Rejects an unknown device without changing any state', () async {
      final result =
          await actuatorService.setActuatorState(name: 'unknown', value: true);
      expect(result.isSuccess, isFalse);
      expect(actuatorService.actuators.isAnyActive, isFalse);
    });

    test('setActuatorState toggles irrigation and records latency < 5s',
        () async {
      final res = await actuatorService.setActuatorState(
          name: 'irrigation', value: true);

      expect(res.isSuccess, isTrue);
      expect(res.updatedActuators.irrigation, isTrue);
      expect(actuatorService.actuators.irrigation, isTrue);
      expect(res.latencySeconds, lessThan(5.0)); // Brief requirement: < 5s
    });

    test('setActuatorState emits updated model on onActuatorsUpdated stream',
        () async {
      expectLater(
        actuatorService.onActuatorsUpdated,
        emits(predicate<ActuatorModel>((a) => a.ventilation == true)),
      );

      await actuatorService.setActuatorState(name: 'ventilation', value: true);
    });

    test('Emergency turnOffAll sets all actuators to false atomically',
        () async {
      await actuatorService.setActuatorState(name: 'irrigation', value: true);
      await actuatorService.setActuatorState(name: 'heater', value: true);
      expect(actuatorService.actuators.activeCount, equals(2));

      final res = await actuatorService.turnOffAll();
      expect(res.isSuccess, isTrue);
      expect(actuatorService.actuators.irrigation, isFalse);
      expect(actuatorService.actuators.heater, isFalse);
      expect(actuatorService.actuators.isAnyActive, isFalse);
      expect(res.latencySeconds, lessThan(5.0));
    });
  });
}
