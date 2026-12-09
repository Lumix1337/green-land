import 'package:flutter/material.dart';
import '../services/greenhouse_provider.dart';
import '../theme/app_theme.dart';

class GreenhouseAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final GreenhouseProvider provider;
  final String? subtitle;
  final Widget? leading;
  final VoidCallback? onOpenNotifications;
  final List<Widget> actions;

  const GreenhouseAppBar({
    super.key,
    required this.title,
    required this.provider,
    this.subtitle,
    this.leading,
    this.onOpenNotifications,
    this.actions = const [],
  });

  @override
  Size get preferredSize => const Size.fromHeight(66);

  @override
  Widget build(BuildContext context) {
    final l10n = provider.l10n;
    final status = l10n
        .tr(provider.isOffline ? 'connection_offline' : 'connection_online');
    return AppBar(
      toolbarHeight: preferredSize.height,
      titleSpacing: leading == null ? 18 : 8,
      leading: leading,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 3),
          Text(subtitle ?? '${provider.greenhouseName} · $status',
              style: const TextStyle(fontSize: 12, color: Colors.white70)),
        ],
      ),
      flexibleSpace: const DecoratedBox(
        decoration: BoxDecoration(
          gradient:
              LinearGradient(colors: [AppTheme.primaryDark, AppTheme.primary]),
        ),
      ),
      actions: [
        ...actions,
        if (onOpenNotifications != null)
          IconButton(
            tooltip: l10n.tr('notifications'),
            onPressed: onOpenNotifications,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Image.asset('assets/figma/notifications.png',
                    width: 38, height: 38),
                if (provider.hasActiveAlert)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppTheme.statusDanger,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(width: 10),
      ],
    );
  }
}
