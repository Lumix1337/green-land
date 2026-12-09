import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/alert_model.dart';
import '../services/greenhouse_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/greenhouse_app_bar.dart';

enum _AlertFilter { all, unread, alerts }

class NotificationsScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onOpenControls;

  const NotificationsScreen({
    super.key,
    required this.onBack,
    required this.onOpenControls,
  });

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _read = <String>{};
  final _received = <String, AlertModel>{};
  var _filter = _AlertFilter.all;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GreenhouseProvider>();
    final l10n = provider.l10n;
    for (final alert in provider.alertService.activeAlerts) {
      _received[alert.id] = alert;
    }
    final unread = _received.keys.where((id) => !_read.contains(id)).length;
    final visible = _received.values
        .where((alert) => switch (_filter) {
              _AlertFilter.all => true,
              _AlertFilter.unread => !_read.contains(alert.id),
              _AlertFilter.alerts => alert.severity != AlertSeverity.info,
            })
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final dateFormat = MaterialLocalizations.of(context);
    DateTime day(DateTime date) => DateUtils.dateOnly(date.toLocal());
    final today = day(DateTime.now());
    final yesterday = DateTime(today.year, today.month, today.day - 1);

    String dateLabel(DateTime date) {
      final alertDay = day(date);
      if (alertDay == today) return l10n.tr('notifications_today');
      if (alertDay == yesterday) return l10n.tr('notifications_yesterday');
      return dateFormat.formatMediumDate(alertDay);
    }

    return Scaffold(
      appBar: GreenhouseAppBar(
        title: l10n.tr('notifications'),
        subtitle:
            '$unread ${l10n.tr(unread == 1 ? 'unread_alert' : 'unread_alerts')}',
        provider: provider,
        leading: IconButton(
          onPressed: widget.onBack,
          tooltip: dateFormat.backButtonTooltip,
          icon:
              Image.asset('assets/figma/alert_back.png', width: 18, height: 18),
        ),
        actions: [
          TextButton(
            onPressed: unread == 0
                ? null
                : () => setState(() => _read.addAll(_received.keys)),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              disabledForegroundColor: Colors.white54,
              backgroundColor: Colors.white.withValues(alpha: 0.15),
              textStyle:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            child: Text(l10n.tr('mark_all_read')),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final (filter, label) in [
                  (_AlertFilter.all, l10n.tr('notifications_all')),
                  (
                    _AlertFilter.unread,
                    '${l10n.tr('notifications_unread')} ($unread)'
                  ),
                  (_AlertFilter.alerts, l10n.tr('notifications_alerts')),
                ])
                  ChoiceChip(
                    label: Text(label),
                    labelStyle: TextStyle(
                      color: _filter == filter
                          ? Colors.white
                          : AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                    backgroundColor: Colors.white,
                    selectedColor: AppTheme.primaryDark,
                    shape: const StadiumBorder(),
                    side: BorderSide(
                        color: _filter == filter
                            ? Colors.transparent
                            : AppTheme.dividerColor),
                    selected: _filter == filter,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _filter = filter),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (visible.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(l10n.tr('no_notifications')),
              ),
            for (var index = 0; index < visible.length; index++) ...[
              if (index == 0 ||
                  day(visible[index].timestamp) !=
                      day(visible[index - 1].timestamp))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    dateLabel(visible[index].timestamp).toUpperCase(),
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 12),
                  ),
                ),
              _AlertTile(
                alert: visible[index],
                unread: !_read.contains(visible[index].id),
                onRead: () => setState(() => _read.add(visible[index].id)),
                onOpenControls: widget.onOpenControls,
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  final AlertModel alert;
  final bool unread;
  final VoidCallback onRead;
  final VoidCallback onOpenControls;

  const _AlertTile({
    required this.alert,
    required this.unread,
    required this.onRead,
    required this.onOpenControls,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GreenhouseProvider>();
    final l10n = provider.l10n;
    final (title, icon, background) = switch (alert.type) {
      AlertType.overheat => (
          l10n.tr('alert_overheat_title'),
          'warning',
          const Color(0xFFFFEBEE)
        ),
      AlertType.freeze => (
          l10n.tr('alert_freeze_title'),
          'warning',
          const Color(0xFFE3F2FD)
        ),
      AlertType.drought || AlertType.criticalDrought => (
          l10n.tr('low_soil_moisture'),
          'water',
          const Color(0xFFFFF3E0)
        ),
      AlertType.offline => (
          l10n.tr('offline_banner_title'),
          'offline',
          AppTheme.surfaceLight
        ),
      _ => (alert.title, 'warning', AppTheme.surfaceLight),
    };
    final actionText = switch (alert.type) {
      AlertType.overheat => l10n.tr('open_controls'),
      AlertType.drought ||
      AlertType.criticalDrought ||
      AlertType.freeze =>
        l10n.tr('nav_control'),
      _ => null,
    };
    return Card(
      child: InkWell(
        onTap: onRead,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: background, borderRadius: BorderRadius.circular(10)),
                child: Image.asset('assets/figma/alert_$icon.png',
                    width: 18, height: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      MaterialLocalizations.of(context).formatTimeOfDay(
                        TimeOfDay.fromDateTime(alert.timestamp.toLocal()),
                      ),
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12),
                    ),
                    if (actionText != null)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            onRead();
                            onOpenControls();
                          },
                          child: Text('$actionText →'),
                        ),
                      ),
                  ],
                ),
              ),
              if (unread)
                Image.asset('assets/figma/alert_unread.png',
                    width: 8, height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
