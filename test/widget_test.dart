// Basic widget smoke test.
//
// The default Flutter counter template was removed: the real app (`MyApp`)
// requires EasyLocalization + ScreenUtil initialization that isn't available
// in a plain unit-test host, so it can't be pumped directly here. Feature-level
// widget tests should set up those dependencies explicitly.
//
// This placeholder verifies the test host renders a trivial widget tree.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('smoke: renders a basic widget tree', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: Text('ok'))),
      ),
    );

    expect(find.text('ok'), findsOneWidget);
  });
}
