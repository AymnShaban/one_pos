import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/basket/presentation/widgets/basket_pos_summary_widgets/editable_small_box.dart';

Future<List<String>> _type(WidgetTester tester, int decimals, String text) async {
  final changes = <String>[];
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 120,
            child: EditableSmallBox(
              value: '0',
              decimals: decimals,
              onChanged: changes.add,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
  return changes;
}

void main() {
  testWidgets('a fils-precise price (3 decimals) can be entered', (t) async {
    final changes = await _type(t, 3, '2.691');
    expect(changes.last, '2.691');
  });

  testWidgets('more digits than allowed are still rejected', (t) async {
    final changes = await _type(t, 3, '2.6915');
    expect(changes, isNot(contains('2.6915')));
  });
}
