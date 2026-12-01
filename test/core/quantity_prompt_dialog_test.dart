import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/widgets/quantity_prompt_dialog.dart';

import '../helpers/pump_app.dart';

void main() {
  test('parseWhole', () {
    expect(QuantityPromptDialog.parseWhole('5'), 5);
    expect(QuantityPromptDialog.parseWhole(' ١٢ '), 12);
    expect(QuantityPromptDialog.parseWhole('0'), 0);
    expect(QuantityPromptDialog.parseWhole('2.5'), isNull);
    expect(QuantityPromptDialog.parseWhole('-1'), isNull);
    expect(QuantityPromptDialog.parseWhole('abc'), isNull);
    expect(QuantityPromptDialog.parseWhole(''), isNull);
  });

  testWidgets('typed text survives a rebuild of the dialog and is returned', (
    tester,
  ) async {
    int? result = -1;
    late StateSetter rebuild;
    await pumpApp(
      tester,
      StatefulBuilder(
        builder: (context, setState) {
          rebuild = setState;
          return Scaffold(
            body: TextButton(
              onPressed: () async =>
                  result = await QuantityPromptDialog.show(context, title: 'Q'),
              child: const Text('open'),
            ),
          );
        },
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '7');
    rebuild(() {});
    await tester.pump();
    expect(find.text('7'), findsOneWidget);
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    expect(result, 7);
    expect(find.byType(QuantityPromptDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
