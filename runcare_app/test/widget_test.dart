import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:runcare_app/main.dart';

void main() {
  testWidgets(
    'Onboarding toggles VI/EN, enters main shell, and renders all 5 prototype tabs cleanly',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const RunCareApp());
      await tester.pumpAndSettle();

      // Onboarding starts in Vietnamese
      expect(find.text('Chào mừng đến với RunCare'), findsOneWidget);
      await tester.tap(find.text('VI -> EN'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to RunCare'), findsOneWidget);

      // Accept medical disclaimer & continue
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Get Started'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      // Main shell AppBar and all 5 prototype bottom navigation labels
      expect(find.text('RunCare - Running & Health'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Run'), findsOneWidget);
      expect(find.text('Academy'), findsOneWidget);
      expect(find.text('Injuries'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      // Default tab is 0 (Home / Coach)
      expect(find.text('WEEKLY GOAL'), findsOneWidget);

      // Switch to Tab 1 (Run)
      await tester.tap(find.text('Run'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('START RUN'), findsOneWidget);

      // Switch to Tab 2 (Academy)
      await tester.tap(find.text('Academy'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('6 Core Evidence-Based Techniques'), findsOneWidget);

      // Switch to Tab 3 (Injuries)
      await tester.tap(find.text('Injuries'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(NavigationBar), findsOneWidget);

      // Switch to Tab 4 (Profile)
      await tester.tap(find.text('Profile'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Aolon Tetra 4 Setup'), findsOneWidget);
      expect(find.textContaining('Biometric Profile'), findsOneWidget);

      // Toggle Dark -> Light theme mode in AppBar
      await tester.tap(find.byIcon(Icons.light_mode_rounded));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
    },
  );
}
