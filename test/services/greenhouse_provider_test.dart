import 'package:flutter_test/flutter_test.dart';
import 'package:green_land/l10n/app_localizations.dart';
import 'package:green_land/models/telemetry_model.dart';
import 'package:green_land/services/greenhouse_provider.dart';

void main() {
  group('GreenhouseProvider Tests', () {
    late GreenhouseProvider provider;

    setUp(() {
      provider = GreenhouseProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('Starts in English and allows switching languages', () {
      expect(provider.language, AppLanguage.en);
      provider.switchLanguage(AppLanguage.kz);
      expect(provider.language, AppLanguage.kz);
    });

    test(
        'Actuator toggle triggers feedback loop (Irrigation increases soil moisture)',
        () async {
      final initialSoil = provider.telemetry.soilMoisture;
      await provider.toggleActuator('irrigation', true);

      expect(provider.actuators.irrigation, isTrue);
      expect(provider.telemetry.soilMoisture, greaterThan(initialSoil));
    });

    test('Ventilation drops air temperature below threshold and clears alert',
        () async {
      provider.triggerOverheatAlert();
      expect(provider.hasActiveAlert, isTrue);

      await provider.toggleActuator('ventilation', true);
      expect(provider.actuators.ventilation, isTrue);
      expect(provider.telemetry.airTemp,
          lessThanOrEqualTo(provider.settings.maxAirTemp));
      expect(provider.hasActiveAlert, isFalse);
    });

    test('Rejects invalid out-of-range thresholds such as -50% (M7)', () {
      final initialSoil = provider.settings.minSoilMoisture;
      final initialTemp = provider.settings.maxAirTemp;

      expect(provider.updateThresholds(minSoil: -50.0), isFalse);
      expect(provider.updateThresholds(maxTemp: 150.0), isFalse);
      expect(provider.settings.minSoilMoisture, equals(initialSoil));
      expect(provider.settings.maxAirTemp, equals(initialTemp));

      expect(provider.updateThresholds(minSoil: 40.0), isTrue);
      expect(provider.settings.minSoilMoisture, equals(40.0));
    });

    test('Offline stress test toggles status accurately (M8)', () {
      expect(provider.isOffline, isFalse);
      provider.toggleOfflineStressTest(true);
      expect(provider.isOffline, isTrue);
    });

    test('M4 auto mode turns irrigation and ventilation ON and OFF automatically',
        () async {
      // 1. Soil moisture drops to 20% -> irrigation turns ON automatically
      provider.telemetryService.setTelemetry(TelemetryModel(
        airTemp: 24.0,
        airHumidity: 60.0,
        soilMoisture: 20.0,
        lightLevel: 12000.0,
        timestamp: DateTime.now(),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 750));
      expect(provider.actuators.irrigation, isTrue);

      // 2. Soil moisture recovers to 55% -> irrigation turns OFF automatically
      provider.telemetryService.setTelemetry(TelemetryModel(
        airTemp: 24.0,
        airHumidity: 60.0,
        soilMoisture: 55.0,
        lightLevel: 12000.0,
        timestamp: DateTime.now(),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 750));
      expect(provider.actuators.irrigation, isFalse);

      // 3. Temperature spikes to 45°C -> ventilation turns ON automatically
      provider.telemetryService.setTelemetry(TelemetryModel(
        airTemp: 45.0,
        airHumidity: 50.0,
        soilMoisture: 55.0,
        lightLevel: 15000.0,
        timestamp: DateTime.now(),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 750));
      expect(provider.actuators.ventilation, isTrue);

      // 4. Temperature cools to 22°C -> ventilation turns OFF automatically
      provider.telemetryService.setTelemetry(TelemetryModel(
        airTemp: 22.0,
        airHumidity: 60.0,
        soilMoisture: 55.0,
        lightLevel: 12000.0,
        timestamp: DateTime.now(),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 750));
      expect(provider.actuators.ventilation, isFalse);
    });

    test('M4 manual mode does not override actuators automatically', () async {
      provider.toggleAutoMode(false);
      provider.telemetryService.setTelemetry(TelemetryModel(
        airTemp: 45.0,
        airHumidity: 50.0,
        soilMoisture: 15.0,
        lightLevel: 12000.0,
        timestamp: DateTime.now(),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 750));
      expect(provider.actuators.irrigation, isFalse);
      expect(provider.actuators.ventilation, isFalse);
    });

    test('M7 schedule, °C/°F units, and interactive tariff savings work with validation',
        () {
      // Temperature units
      provider.setUseFahrenheit(true);
      expect(provider.settings.tempUnit, equals('°F'));
      expect(provider.settings.displayTemp(25.0), closeTo(77.0, 0.01));
      expect(provider.settings.toCelsius(77.0), closeTo(25.0, 0.01));

      // Schedule validation
      expect(provider.updateSchedule(nightStartHour: 25), isFalse);
      expect(provider.updateSchedule(nightStartHour: 8, nightEndHour: 8), isFalse);
      expect(
        provider.updateSchedule(
          nightStartHour: 22,
          nightEndHour: 6,
          wateringSchedule: '07:00 & 20:00',
        ),
        isTrue,
      );
      expect(provider.settings.nightTariffWindow, equals('22:00–06:00'));
      expect(provider.settings.wateringSchedule, equals('07:00 & 20:00'));

      // Interactive tariffs (Extra Feature) + negative rejection
      final baselineSavings = provider.energySavings.monthlySavedTenge;
      expect(provider.updateTariffs(dayTariff: -50.0), isFalse);
      expect(provider.updateTariffs(nightTariff: 0.0), isFalse);
      expect(provider.updateTariffs(dayTariff: 42.0, nightTariff: 10.0), isTrue);
      expect(
          provider.energySavings.monthlySavedTenge, greaterThan(baselineSavings));
    });
  });
}
