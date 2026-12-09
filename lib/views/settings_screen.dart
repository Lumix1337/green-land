import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/greenhouse_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/greenhouse_app_bar.dart';
import '../l10n/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  final VoidCallback onLogout;
  final VoidCallback onOpenDashboard;
  final VoidCallback? onOpenNotifications;

  const SettingsScreen(
      {super.key,
      required this.onLogout,
      required this.onOpenDashboard,
      this.onOpenNotifications});

  Future<void> _showNumericDialog({
    required BuildContext context,
    required String title,
    required String unit,
    required double currentValue,
    required double min,
    required double max,
    int decimals = 0,
    required ValueChanged<double> onSaved,
  }) async {
    final controller =
        TextEditingController(text: currentValue.toStringAsFixed(decimals));
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title, style: const TextStyle(fontSize: 16)),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                  signed: true, decimal: true),
              decoration: InputDecoration(
                suffixText: unit,
                helperText:
                    '${min.toStringAsFixed(decimals)}–${max.toStringAsFixed(decimals)} $unit',
              ),
              validator: (raw) {
                final parsed =
                    double.tryParse((raw ?? '').trim().replaceAll(',', '.'));
                if (parsed == null ||
                    !parsed.isFinite ||
                    parsed < min ||
                    parsed > max) {
                  return 'Allowed range: ${min.toStringAsFixed(decimals)}–${max.toStringAsFixed(decimals)} $unit';
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  onSaved(
                      double.parse(controller.text.trim().replaceAll(',', '.')));
                  Navigator.of(dialogContext).pop();
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    controller.dispose();
  }

  Future<void> _showNightScheduleDialog(
    BuildContext context,
    GreenhouseProvider provider,
  ) async {
    final settings = provider.settings;
    final startCtrl =
        TextEditingController(text: '${settings.nightTariffStartHour}');
    final endCtrl =
        TextEditingController(text: '${settings.nightTariffEndHour}');
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(provider.l10n.tr('night_tariff_schedule_label'),
              style: const TextStyle(fontSize: 16)),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: startCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Start hour (0–23)',
                    suffixText: ':00',
                  ),
                  validator: (raw) {
                    final v = int.tryParse((raw ?? '').trim());
                    if (v == null || v < 0 || v > 23) {
                      return 'Enter an hour from 0 to 23';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: endCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'End hour (0–23)',
                    suffixText: ':00',
                  ),
                  validator: (raw) {
                    final v = int.tryParse((raw ?? '').trim());
                    final s = int.tryParse(startCtrl.text.trim());
                    if (v == null || v < 0 || v > 23) {
                      return 'Enter an hour from 0 to 23';
                    }
                    if (s != null && v == s) {
                      return 'Start and end hour must differ';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  provider.updateSchedule(
                    nightStartHour: int.parse(startCtrl.text.trim()),
                    nightEndHour: int.parse(endCtrl.text.trim()),
                  );
                  Navigator.of(dialogContext).pop();
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    startCtrl.dispose();
    endCtrl.dispose();
  }

  Widget _threshold({
    required BuildContext context,
    required String title,
    required String unit,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
    required ValueChanged<double> onSaved,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(
                child: Text(title,
                    style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600))),
            TextButton(
              onPressed: () => _showNumericDialog(
                context: context,
                title: title,
                unit: unit,
                currentValue: value,
                min: min,
                max: max,
                onSaved: onSaved,
              ),
              child: Text('${value.toStringAsFixed(0)}$unit'),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          semanticFormatterCallback: (value) => '$title ${value.round()}$unit',
          onChanged: onChanged,
          onChangeEnd: onSaved,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GreenhouseProvider>();
    final l10n = provider.l10n;
    final settings = provider.settings;
    final email = provider.userEmail.trim();
    final tempUnit = settings.tempUnit;

    final maxTempDisplay = settings.displayTemp(settings.maxAirTemp);
    final maxTempMin = settings.displayTemp(22.0);
    final maxTempMax = settings.displayTemp(38.0);

    final minTempDisplay = settings.displayTemp(settings.minAirTemp);
    final minTempMin = settings.displayTemp(10.0);
    final minTempMax = settings.displayTemp(24.0);

    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: GreenhouseAppBar(
        title: l10n.tr('settings_title'),
        provider: provider,
        onOpenNotifications: onOpenNotifications,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.tr('account_title'),
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700)),
                      if (email.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(email,
                            style: const TextStyle(
                                fontSize: 12, color: AppTheme.textSecondary)),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // LANGUAGE SWITCHER (Bonus credit in creative part)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.tr('lang_selector_title'),
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppTheme.dividerColor,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          for (final (language, label) in [
                            (AppLanguage.en, 'English'),
                            (AppLanguage.ru, 'Russian'),
                            (AppLanguage.kz, 'Kazakh'),
                          ])
                            Expanded(
                              child: Semantics(
                                selected: provider.language == language,
                                child: TextButton(
                                  onPressed: () =>
                                      provider.switchLanguage(language),
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(0, 40),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 2),
                                    backgroundColor:
                                        provider.language == language
                                            ? AppTheme.primary
                                            : Colors.transparent,
                                    foregroundColor:
                                        provider.language == language
                                            ? Colors.white
                                            : AppTheme.textSecondary,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(11)),
                                    textStyle: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700),
                                  ),
                                  child: Text(label),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    // M7 TEMPERATURE UNITS (°C / °F)
                    Text(l10n.tr('temp_units_title'),
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppTheme.dividerColor,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          for (final (isF, label) in [
                            (false, '°C (Celsius)'),
                            (true, '°F (Fahrenheit)'),
                          ])
                            Expanded(
                              child: Semantics(
                                selected: settings.useFahrenheit == isF,
                                child: TextButton(
                                  onPressed: () =>
                                      provider.setUseFahrenheit(isF),
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(0, 40),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4),
                                    backgroundColor:
                                        settings.useFahrenheit == isF
                                            ? AppTheme.primary
                                            : Colors.transparent,
                                    foregroundColor:
                                        settings.useFahrenheit == isF
                                            ? Colors.white
                                            : AppTheme.textSecondary,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(11)),
                                    textStyle: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700),
                                  ),
                                  child: Text(label),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // M7 AUTOMATION THRESHOLDS
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.tr('thresholds_header'),
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      _threshold(
                        context: context,
                        title: l10n.tr('min_soil_threshold'),
                        unit: '%',
                        value: settings.minSoilMoisture,
                        min: 15,
                        max: 60,
                        divisions: 9,
                        onChanged: (value) => provider.updateThresholds(
                            minSoil: value, persist: false),
                        onSaved: (value) =>
                            provider.updateThresholds(minSoil: value),
                      ),
                      _threshold(
                        context: context,
                        title: l10n.tr('max_temp_threshold'),
                        unit: tempUnit,
                        value: maxTempDisplay,
                        min: maxTempMin,
                        max: maxTempMax,
                        divisions: 16,
                        onChanged: (value) => provider.updateThresholds(
                            maxTemp: settings.toCelsius(value), persist: false),
                        onSaved: (value) => provider.updateThresholds(
                            maxTemp: settings.toCelsius(value)),
                      ),
                      _threshold(
                        context: context,
                        title: l10n.tr('min_temp_threshold'),
                        unit: tempUnit,
                        value: minTempDisplay,
                        min: minTempMin,
                        max: minTempMax,
                        divisions: 14,
                        onChanged: (value) => provider.updateThresholds(
                            minTemp: settings.toCelsius(value), persist: false),
                        onSaved: (value) => provider.updateThresholds(
                            minTemp: settings.toCelsius(value)),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // M7 SCHEDULE + WEEK 6 EXTRA FEATURE (INTERACTIVE ENERGY TARIFFS)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.tr('schedule_and_tariffs_header'),
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      Text(l10n.tr('watering_schedule_label'),
                          style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final slot in [
                            '06:00 & 19:00',
                            '07:00 & 20:00',
                            '05:30 & 18:30',
                          ])
                            ChoiceChip(
                              label: Text(slot),
                              selected: settings.wateringSchedule == slot,
                              selectedColor: AppTheme.primary,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: settings.wateringSchedule == slot
                                    ? Colors.white
                                    : AppTheme.textSecondary,
                              ),
                              showCheckmark: false,
                              onSelected: (_) => provider.updateSchedule(
                                  wateringSchedule: slot),
                            ),
                        ],
                      ),
                      const Divider(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(l10n.tr('night_tariff_schedule_label'),
                                style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                          ),
                          TextButton(
                            onPressed: () =>
                                _showNightScheduleDialog(context, provider),
                            child: Text(settings.nightTariffWindow),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(l10n.tr('day_tariff_label'),
                                style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                          ),
                          TextButton(
                            onPressed: () => _showNumericDialog(
                              context: context,
                              title: l10n.tr('day_tariff_label'),
                              unit: '₸/kWh',
                              currentValue: settings.dayTariffKzt,
                              min: 1.0,
                              max: 500.0,
                              decimals: 2,
                              onSaved: (v) =>
                                  provider.updateTariffs(dayTariff: v),
                            ),
                            child: Text(
                                '₸${settings.dayTariffKzt.toStringAsFixed(2)}'),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(l10n.tr('night_tariff_label'),
                                style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                          ),
                          TextButton(
                            onPressed: () => _showNumericDialog(
                              context: context,
                              title: l10n.tr('night_tariff_label'),
                              unit: '₸/kWh',
                              currentValue: settings.nightTariffKzt,
                              min: 1.0,
                              max: 500.0,
                              decimals: 2,
                              onSaved: (v) =>
                                  provider.updateTariffs(nightTariff: v),
                            ),
                            child: Text(
                                '₸${settings.nightTariffKzt.toStringAsFixed(2)}'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Material(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    provider.toggleOfflineStressTest(true);
                    onOpenDashboard();
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(13),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.tr('test_offline_mode'),
                          style: const TextStyle(
                            color: Color(0xFFA65100),
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${l10n.tr('cached_readings')} →',
                          style: const TextStyle(
                            color: Color(0xFFA65100),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // LOGOUT BUTTON (M1)
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primary,
                  side: const BorderSide(color: AppTheme.primary),
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: provider.commandInProgress
                    ? null
                    : () async {
                        try {
                          await provider.logout();
                          if (context.mounted) onLogout();
                        } catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(l10n.tr('sign_out_failed'))),
                            );
                          }
                        }
                      },
                child: Text(l10n.tr('btn_logout')),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
