import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/greenhouse_provider.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'notifications_screen.dart';
import 'control_screen.dart';
import 'analytics_screen.dart';
import 'settings_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final VoidCallback onLogout;

  const MainNavigationScreen({super.key, required this.onLogout});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  bool _showNotifications = false;

  void _openNotifications() => setState(() => _showNotifications = true);

  void _selectTab(int index) => setState(() {
        _currentIndex = index;
        _showNotifications = false;
      });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GreenhouseProvider>();
    final l10n = provider.l10n;

    final screens = [
      DashboardScreen(
        onOpenControls: () => _selectTab(1),
        onOpenNotifications: _openNotifications,
      ),
      ControlScreen(onOpenNotifications: _openNotifications),
      AnalyticsScreen(onOpenNotifications: _openNotifications),
      SettingsScreen(
        onLogout: widget.onLogout,
        onOpenDashboard: () => _selectTab(0),
        onOpenNotifications: _openNotifications,
      ),
      NotificationsScreen(
        onBack: () => _selectTab(_currentIndex),
        onOpenControls: () => _selectTab(1),
      ),
    ];

    final showGlobalAlert = provider.hasActiveAlert &&
        !provider.isOffline &&
        !_showNotifications &&
        _currentIndex != 0 &&
        provider.alertMessage != null;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: _showNotifications ? screens.length - 1 : _currentIndex,
              children: screens,
            ),
          ),
          if (showGlobalAlert)
            Material(
              color: AppTheme.statusDanger,
              child: InkWell(
                onTap: () => _selectTab(1),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          provider.alertMessage!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${l10n.tr('nav_control')} →',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        height: 76,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE8F5E9),
        onDestinationSelected: _selectTab,
        destinations: [
          NavigationDestination(
            icon: Image.asset('assets/figma/dashboard.png',
                width: 21, height: 21),
            label: l10n.tr('nav_dashboard'),
          ),
          NavigationDestination(
            icon:
                Image.asset('assets/figma/controls.png', width: 21, height: 21),
            label: l10n.tr('nav_control'),
          ),
          NavigationDestination(
            icon: Image.asset('assets/figma/analytics.png',
                width: 21, height: 21),
            label: l10n.tr('nav_analytics'),
          ),
          NavigationDestination(
            icon:
                Image.asset('assets/figma/settings.png', width: 21, height: 21),
            label: l10n.tr('nav_settings'),
          ),
        ],
      ),
    );
  }
}
