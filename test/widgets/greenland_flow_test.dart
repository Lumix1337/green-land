import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_land/main.dart';
import 'package:green_land/services/greenhouse_provider.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('English mobile auth and dashboard flows fit the design viewport',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final provider = GreenhouseProvider();
    final errorBuilder = ErrorWidget.builder;

    try {
      await tester.pumpWidget(ChangeNotifierProvider.value(
        value: provider,
        child: const GreenLandApp(),
      ));

      expect(find.text('Try demo as Erlan'), findsNothing);
      await tester.tap(find.text('New to GreenLand? Sign up'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm password'), findsOneWidget);
      expect(find.text('erlan.agrotech@gmail.com'), findsNothing);
      await tester.tap(find.text('Already have an account? Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);

      await tester.enterText(
          find.byType(TextFormField).at(0), 'farmer@greenland.kz');
      await tester.enterText(find.byType(TextFormField).at(1), 'greenland2026');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Greenhouse #1 · Online'), findsOneWidget);
      expect(find.text('Monthly energy savings'), findsOneWidget);

      await tester.tap(find.text('Simulate overheating'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open ventilation controls →'));
      await tester.pumpAndSettle();
      expect(find.text('Equipment controls'), findsOneWidget);

      final navigation =
          tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(
        navigation.destinations
            .cast<NavigationDestination>()
            .map((destination) => destination.label),
        ['Dashboard', 'Controls', 'Analytics', 'Settings'],
      );

      await tester.tap(find.text('Dashboard'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('1 unread alert'), findsOneWidget);
      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();
      expect(find.text('0 unread alerts'), findsOneWidget);

      await tester.tap(find.text('Open ventilation controls →'));
      await tester.pumpAndSettle();
      expect(find.text('Equipment controls'), findsOneWidget);

      await tester.tap(find.text('Analytics'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('7 days'));
      await tester.pumpAndSettle();
      expect(find.text('Low soil moisture'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Monthly energy savings'), findsNothing);
      final simulateOffline = find.text('Simulate connection loss');
      await tester.ensureVisible(simulateOffline);
      await tester.tap(simulateOffline);
      await tester.pumpAndSettle();
      expect(find.text('Greenhouse #1 · Offline'), findsOneWidget);

      final restoreConnection = find.text('Restore connection');
      await tester.ensureVisible(restoreConnection);
      await tester.tap(restoreConnection);
      await tester.pumpAndSettle();
      expect(find.text('Greenhouse #1 · Online'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Sign out'));
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byType(TextFormField).at(0), 'farmer@greenland.kz');
      await tester.enterText(find.byType(TextFormField).at(1), 'incorrect1');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Invalid email or password.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      provider.dispose();
      ErrorWidget.builder = errorBuilder;
    }
  });
}
