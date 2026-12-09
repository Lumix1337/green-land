class SettingsModel {
  final bool autoMode;
  final double minSoilMoisture;
  final double maxAirTemp;
  final double minAirTemp;
  final double dayTariffKzt;
  final double nightTariffKzt;
  final double monthlySavedTenge;
  final bool useFahrenheit;
  final int nightTariffStartHour;
  final int nightTariffEndHour;
  final String wateringSchedule;

  const SettingsModel({
    required this.autoMode,
    required this.minSoilMoisture,
    required this.maxAirTemp,
    required this.minAirTemp,
    required this.dayTariffKzt,
    required this.nightTariffKzt,
    required this.monthlySavedTenge,
    this.useFahrenheit = false,
    this.nightTariffStartHour = 23,
    this.nightTariffEndHour = 7,
    this.wateringSchedule = '06:00 & 19:00',
  });

  /// Converts a Celsius temperature into the user's selected unit (°C or °F).
  double displayTemp(double celsius) =>
      useFahrenheit ? (celsius * 9.0 / 5.0) + 32.0 : celsius;

  /// Converts a user-entered temperature back into Celsius for internal rules & DB.
  double toCelsius(double displayed) =>
      useFahrenheit ? (displayed - 32.0) * 5.0 / 9.0 : displayed;

  String get tempUnit => useFahrenheit ? '°F' : '°C';

  String get nightTariffWindow {
    final start = nightTariffStartHour.toString().padLeft(2, '0');
    final end = nightTariffEndHour.toString().padLeft(2, '0');
    return '$start:00–$end:00';
  }

  SettingsModel copyWith({
    bool? autoMode,
    double? minSoilMoisture,
    double? maxAirTemp,
    double? minAirTemp,
    double? dayTariffKzt,
    double? nightTariffKzt,
    double? monthlySavedTenge,
    bool? useFahrenheit,
    int? nightTariffStartHour,
    int? nightTariffEndHour,
    String? wateringSchedule,
  }) {
    return SettingsModel(
      autoMode: autoMode ?? this.autoMode,
      minSoilMoisture: minSoilMoisture ?? this.minSoilMoisture,
      maxAirTemp: maxAirTemp ?? this.maxAirTemp,
      minAirTemp: minAirTemp ?? this.minAirTemp,
      dayTariffKzt: dayTariffKzt ?? this.dayTariffKzt,
      nightTariffKzt: nightTariffKzt ?? this.nightTariffKzt,
      monthlySavedTenge: monthlySavedTenge ?? this.monthlySavedTenge,
      useFahrenheit: useFahrenheit ?? this.useFahrenheit,
      nightTariffStartHour: nightTariffStartHour ?? this.nightTariffStartHour,
      nightTariffEndHour: nightTariffEndHour ?? this.nightTariffEndHour,
      wateringSchedule: wateringSchedule ?? this.wateringSchedule,
    );
  }

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      autoMode: json['auto_mode'] as bool? ?? true,
      minSoilMoisture:
          (json['min_soil_moisture'] as num?)?.toDouble() ?? 30.0,
      maxAirTemp: (json['max_air_temp'] as num?)?.toDouble() ?? 28.0,
      minAirTemp: (json['min_air_temp'] as num?)?.toDouble() ?? 18.0,
      dayTariffKzt: (json['day_tariff_kzt'] as num?)?.toDouble() ?? 28.50,
      nightTariffKzt: (json['night_tariff_kzt'] as num?)?.toDouble() ?? 11.20,
      monthlySavedTenge:
          (json['monthly_saved_tenge'] as num?)?.toDouble() ?? 48200.0,
      useFahrenheit: json['use_fahrenheit'] as bool? ?? false,
      nightTariffStartHour:
          (json['night_tariff_start_hour'] as num?)?.toInt() ?? 23,
      nightTariffEndHour:
          (json['night_tariff_end_hour'] as num?)?.toInt() ?? 7,
      wateringSchedule:
          json['watering_schedule'] as String? ?? '06:00 & 19:00',
    );
  }

  static SettingsModel initial() {
    return const SettingsModel(
      autoMode: true,
      minSoilMoisture: 30.0,
      maxAirTemp: 28.0,
      minAirTemp: 18.0,
      dayTariffKzt: 28.50,
      nightTariffKzt: 11.20,
      monthlySavedTenge: 48200.0,
    );
  }
}
