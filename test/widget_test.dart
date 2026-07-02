import 'package:flutter_test/flutter_test.dart';
import 'package:sinyalcare_360_flutter/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SinyalCareApp());
    expect(find.byType(SinyalCareApp), findsOneWidget);
  });
}
