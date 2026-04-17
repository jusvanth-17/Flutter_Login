// Smoke test for the login app. The default counter-app test that Flutter
// generates doesn't apply here — this project has no counter — so this test
// just verifies that LoginApp builds without throwing.

import 'package:flutter_test/flutter_test.dart';

import 'package:login_app/main.dart';

void main() {
  testWidgets('LoginApp builds', (WidgetTester tester) async {
    await tester.pumpWidget(const LoginApp());
    // A pump with a finite duration flushes any initial animations without
    // waiting for the long-running aurora controllers (which repeat forever
    // and would hang pumpAndSettle).
    await tester.pump(const Duration(milliseconds: 100));
  });
}
