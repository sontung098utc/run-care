import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:runcare_app/main.dart';

void main() {
  testWidgets(
    'Onboarding toggles VI/EN and enters main shell after accepting disclaimer',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const RunCareApp());
      await tester.pumpAndSettle();

      expect(find.text('Chào mừng đến với RunCare'), findsOneWidget);
      await tester.tap(find.text('VI -> EN'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to RunCare'), findsOneWidget);

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(find.text('RunCare - Running & Health'), findsOneWidget);
      expect(find.text('Aolon 4'), findsOneWidget);
    },
  );
}
