import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/greenhouse_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/greenhouse_app_bar.dart';
import '../l10n/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  final VoidCallback onLogout;
  final VoidCallback? onOpenNotifications;

  const SettingsScreen(
      {super.key, required this.onLogout, this.onOpenNotifications});

  Future<void> _showThresholdDialog({
    required BuildContext context,
    required String title,
    required String unit,
    required double currentValue,
    required double min,
    required double max,
    required ValueChanged<double> onSaved,
  }) async {
    final controller =
        TextEditingController(text: currentValue.toStringAsFixed(0));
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
                    '${min.toStringAsFixed(0)}–${max.toStringAsFixed(0)} $unit',
              ),
              validator: (raw) {
                final parsed = double.tryParse((raw ?? '').trim());
                if (parsed == null ||
                    !parsed.isFinite ||
                    parsed < min ||
                    parsed > max) {
                  return 'Allowed range: ${min.toStringAsFixed(0)}–${max.toStringAsFixed(0)} $unit';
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
                  onSaved(double.parse(controller.text.trim()));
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
              onPressed: () => _showThresholdDialog(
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
                  ],
                ),
              ),

              const SizedBox(height: 12),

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
                        unit: '°C',
                        value: settings.maxAirTemp,
                        min: 22,
                        max: 38,
                        divisions: 16,
                        onChanged: (value) => provider.updateThresholds(
                            maxTemp: value, persist: false),
                        onSaved: (value) =>
                            provider.updateThresholds(maxTemp: value),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // DEFENSE STRESS TEST SWITCH (M8)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFFE082)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.bug_report_rounded,
                        color: Color(0xFFF57F17), size: 24),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.tr('test_offline_mode'),
                            style: const TextStyle(
                              color: Color(0xFFE65100),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.tr('cached_readings'),
                            style: const TextStyle(
                              color: Color(0xFF8D6E63),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: provider.isOffline,
                      activeThumbColor: const Color(0xFFE65100),
                      onChanged: (val) => provider.toggleOfflineStressTest(val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // LOGOUT BUTTON (M1)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.statusDanger,
                  side: const BorderSide(color: AppTheme.dividerColor),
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
                icon: const Icon(Icons.logout_rounded,
                    color: AppTheme.statusDanger),
                label: Text(l10n.tr('btn_logout')),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
