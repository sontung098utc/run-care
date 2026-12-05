import 'package:flutter_test/flutter_test.dart';
import 'package:runcare_app/main.dart';

void main() {
  testWidgets('RunCareApp renders Vietnamese default and toggles to English', (
    tester,
  ) async {
    await tester.pumpWidget(const RunCareApp());
    await tester.pumpAndSettle();

    expect(find.text('RunCare - Chạy bộ & Sức khỏe'), findsOneWidget);
    expect(find.text('VI -> EN'), findsOneWidget);

    await tester.tap(find.text('VI -> EN'));
    await tester.pumpAndSettle();

    expect(find.text('RunCare - Running & Health'), findsOneWidget);
    expect(find.text('EN -> VI'), findsOneWidget);
  });
}
