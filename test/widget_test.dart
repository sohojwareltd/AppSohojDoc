import 'package:flutter_test/flutter_test.dart';

import 'package:sohojdoctor/main.dart';

void main() {
  testWidgets('Splash screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('MediCare'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
  });
}
