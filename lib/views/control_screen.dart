import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/greenhouse_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/greenhouse_app_bar.dart';
import '../widgets/actuator_card.dart';

class ControlScreen extends StatelessWidget {
  final VoidCallback? onOpenNotifications;

  const ControlScreen({super.key, this.onOpenNotifications});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GreenhouseProvider>();
    final l10n = provider.l10n;
    final actuators = provider.actuators;

    final canSend = provider.canControl && !provider.commandInProgress;
    Future<void> send(Future<bool> result) async {
      final confirmed = await result;
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(
              l10n.tr(confirmed ? 'command_confirmed' : 'command_unconfirmed')),
        ));
    }

    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      appBar: GreenhouseAppBar(
        title: l10n.tr('control_title'),
        provider: provider,
        onOpenNotifications: onOpenNotifications,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // COMMAND LATENCY INDICATOR (Requirement: < 5s)
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        l10n.tr(provider.isOffline
                            ? 'offline_banner_title'
                            : 'equipment_online'),
                        style: const TextStyle(
                            color: AppTheme.primaryDark,
                            fontSize: 14,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    if (provider.commandInProgress)
                      Text(l10n.tr('command_sending'))
                    else if (provider.hasCommandConfirmation)
                      Text(
                        '${l10n.tr('latency_indicator')}: ${provider.commandLatencySeconds.toStringAsFixed(2)} s',
                        style: const TextStyle(
                            color: AppTheme.primaryDark, fontSize: 12),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ACTUATOR 1: IRRIGATION (Капельный полив)
              ActuatorCard(
                title: l10n.tr('actuator_irrigation'),
                description: l10n.tr('actuator_irrigation_desc'),
                icon: Icons.water_rounded,
                isActive: actuators.irrigation,
                activeText: l10n.tr('state_active'),
                inactiveText: l10n.tr('state_inactive'),
                onToggle: canSend
                    ? (value) =>
                        send(provider.toggleActuator('irrigation', value))
                    : null,
              ),

              const SizedBox(height: 14),

              // ACTUATOR 2: VENTILATION (Фрамуги / Окна)
              ActuatorCard(
                title: l10n.tr('actuator_ventilation'),
                description: l10n.tr('actuator_ventilation_desc'),
                icon: Icons.air_rounded,
                isActive: actuators.ventilation,
                activeText: l10n.tr('state_active'),
                inactiveText: l10n.tr('state_inactive'),
                onToggle: canSend
                    ? (value) =>
                        send(provider.toggleActuator('ventilation', value))
                    : null,
              ),

              const SizedBox(height: 14),

              // ACTUATOR 3: HEATING (Отопление / Тепловентилятор)
              ActuatorCard(
                title: l10n.tr('actuator_heater'),
                description: l10n.tr('actuator_heater_desc'),
                icon: Icons.whatshot_rounded,
                isActive: actuators.heater,
                activeText: l10n.tr('state_active'),
                inactiveText: l10n.tr('state_inactive'),
                onToggle: canSend
                    ? (value) => send(provider.toggleActuator('heater', value))
                    : null,
              ),

              const SizedBox(height: 14),

              // ACTUATOR 4: LIGHTING (Фитоосвещение)
              ActuatorCard(
                title: l10n.tr('actuator_lighting'),
                description: l10n.tr('actuator_lighting_desc'),
                icon: Icons.lightbulb_rounded,
                isActive: actuators.lighting,
                activeText: l10n.tr('state_active'),
                inactiveText: l10n.tr('state_inactive'),
                onToggle: canSend
                    ? (value) =>
                        send(provider.toggleActuator('lighting', value))
                    : null,
              ),

              const SizedBox(height: 24),

              // EMERGENCY ALL-STOP BUTTON
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: BorderSide.none,
                  backgroundColor: const Color(0xFFFFEBEE),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: canSend ? () => send(provider.turnOffAll()) : null,
                child: Text(
                  l10n.tr('btn_turn_all_off'),
                  style: const TextStyle(
                    color: AppTheme.statusDanger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
