import 'package:flutter_test/flutter_test.dart';
import 'package:nur_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const NurApp());
    expect(find.byType(NurApp), findsOneWidget);
  });
}
