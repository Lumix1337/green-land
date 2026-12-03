import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/greenhouse_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/greenhouse_app_bar.dart';

class DigitalTwinScreen extends StatefulWidget {
  final VoidCallback onOpenNotifications;

  const DigitalTwinScreen({super.key, required this.onOpenNotifications});

  @override
  State<DigitalTwinScreen> createState() => _DigitalTwinScreenState();
}

class _DigitalTwinScreenState extends State<DigitalTwinScreen> {
  int _view = 0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GreenhouseProvider>();
    final l10n = provider.l10n;
    final telemetry = provider.telemetry;
    final actuators = provider.actuators;
    final canSend = provider.canControl && !provider.commandInProgress;
    final readings = [
      (telemetry.airTemp, '°C', l10n.tr('param_air_temp')),
      (telemetry.airHumidity, '%', l10n.tr('param_air_humidity')),
      (telemetry.soilMoisture, '%', l10n.tr('param_soil_moisture')),
      (telemetry.lightLevelKLux, 'kLux', l10n.tr('param_light_level')),
    ];
    final viewOptions = [
      'twin_overview',
      'twin_inside',
      'twin_vents',
      'twin_top'
    ];
    final (alignment, scale) = switch (_view) {
      1 => (Alignment.bottomCenter, 1.65),
      2 => (Alignment.topRight, 1.75),
      3 => (Alignment.topCenter, 1.45),
      _ => (Alignment.center, 1.0),
    };

    Widget device(String id, String icon, String label, bool on) {
      return Expanded(
        child: Semantics(
          toggled: on,
          child: OutlinedButton(
            onPressed: canSend
                ? () async {
                    final confirmed = await provider.toggleActuator(id, !on);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(
                          content: Text(l10n.tr(
                        confirmed ? 'command_confirmed' : 'command_unconfirmed',
                      ))));
                  }
                : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: on ? Colors.white : AppTheme.textPrimary,
              backgroundColor: on ? AppTheme.primary : Colors.white,
              side: const BorderSide(color: AppTheme.dividerColor),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Row(
              children: [
                Image.asset('assets/figma/twin_$icon.png',
                    width: 17,
                    height: 17,
                    color: on ? Colors.white : AppTheme.primaryDark),
                const SizedBox(width: 6),
                Expanded(
                    child: Text(label, style: const TextStyle(fontSize: 12))),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: GreenhouseAppBar(
        title: l10n.tr('digital_twin'),
        provider: provider,
        onOpenNotifications: widget.onOpenNotifications,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            Row(
              children: [
                for (final (index, reading) in readings.indexed) ...[
                  if (index > 0) const SizedBox(width: 7),
                  Expanded(
                    child: Semantics(
                      label: reading.$3,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(children: [
                            Text(
                                provider.hasTelemetry
                                    ? reading.$1.toStringAsFixed(
                                        index == 1 || index == 2 ? 0 : 1)
                                    : '–',
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryDark)),
                            Text(reading.$2,
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textSecondary)),
                          ]),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            Container(
              height: 306,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.primary),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedScale(
                    scale: scale,
                    alignment: alignment,
                    duration: const Duration(milliseconds: 220),
                    child: Image.asset('assets/figma/digital_twin.png',
                        fit: BoxFit.cover),
                  ),
                  const DecoratedBox(
                      decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x590D2912),
                        Color(0x000D2912),
                        Color(0x730D2912)
                      ],
                    ),
                  )),
                  Positioned(
                    bottom: 9,
                    left: 9,
                    right: 9,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xEC142416),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(5),
                        child: Row(children: [
                          for (final (index, label) in viewOptions.indexed)
                            Expanded(
                                child: Semantics(
                              selected: _view == index,
                              child: TextButton(
                                onPressed: () => setState(() => _view = index),
                                style: TextButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 2),
                                  foregroundColor: Colors.white,
                                  backgroundColor: _view == index
                                      ? AppTheme.primary
                                      : Colors.transparent,
                                  textStyle: const TextStyle(fontSize: 11),
                                ),
                                child: Text(l10n.tr(label),
                                    textAlign: TextAlign.center),
                              ),
                            )),
                        ]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(l10n.tr('twin_actuators'),
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(children: [
              device('irrigation', 'irrigation', l10n.tr('actuator_irrigation'),
                  actuators.irrigation),
              const SizedBox(width: 8),
              device('ventilation', 'ventilation',
                  l10n.tr('actuator_ventilation'), actuators.ventilation),
            ]),
            Row(children: [
              device('heater', 'heating', l10n.tr('actuator_heater'),
                  actuators.heater),
              const SizedBox(width: 8),
              device('lighting', 'lighting', l10n.tr('actuator_lighting'),
                  actuators.lighting),
            ]),
            if (provider.supabaseService.isMockMode) ...[
              const SizedBox(height: 12),
              Text(l10n.tr('twin_stress'),
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                    child: OutlinedButton.icon(
                  icon: Image.asset('assets/figma/twin_overheat.png',
                      width: 16, height: 16),
                  label: Text(l10n.tr('scenario2_overheat')),
                  onPressed: provider.triggerOverheatAlert,
                )),
                const SizedBox(width: 8),
                Expanded(
                    child: ElevatedButton.icon(
                  icon: Image.asset('assets/figma/twin_reset.png',
                      width: 16, height: 16),
                  label: Text(l10n.tr('twin_reset')),
                  onPressed: provider.resetSimulatedReadings,
                )),
              ]),
            ],
          ],
        ),
      ),
    );
  }
}
