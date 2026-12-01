import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/widgets/data/app_date_picker_today.dart';
import 'package:one_pos/features/main_reports/shared/presentation/widgets/report_date_range_fields.dart';

import '../helpers/pump_app.dart';

void main() {
  tearDown(() async => GetIt.I.reset());

  final today = DateUtils.dateOnly(DateTime.now());
  const todayKey = ValueKey('app_date_picker_today');

  test('Today is allowed only inside the picker bounds', () {
    final now = DateTime(2026, 11, 30, 18, 45);
    expect(
      AppDatePickerTodayFrame.allows(
        now,
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 30),
      ),
      isTrue,
    );
    expect(
      AppDatePickerTodayFrame.allows(
        now,
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 29),
      ),
      isFalse,
    );
    expect(
      AppDatePickerTodayFrame.allows(
        now,
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 31),
      ),
      isFalse,
    );
  });

  Future<(List<DateTime>, List<DateTime>)> pumpRange(
    WidgetTester tester,
    DateTime from,
    DateTime to,
  ) async {
    final froms = <DateTime>[];
    final tos = <DateTime>[];
    await pumpApp(
      tester,
      Scaffold(
        body: ReportDateRangeRow(
          fromDate: from,
          toDate: to,
          onFromChanged: froms.add,
          onToChanged: tos.add,
        ),
      ),
    );
    return (froms, tos);
  }

  testWidgets('Today in the To picker selects the current date only', (
    tester,
  ) async {
    final from = today.subtract(const Duration(days: 10));
    final (froms, tos) = await pumpRange(
      tester,
      from,
      today.subtract(const Duration(days: 3)),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(ReportDateField).last,
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.byKey(todayKey));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
    expect(tos, [today]);
    expect(froms, isEmpty);
  });

  testWidgets('Today is disabled when it is outside the allowed range', (
    tester,
  ) async {
    await pumpRange(
      tester,
      today.subtract(const Duration(days: 10)),
      today.subtract(const Duration(days: 3)),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(ReportDateField).first,
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    final button = tester.widget<ButtonStyleButton>(find.byKey(todayKey));
    expect(button.onPressed, isNull);
  });
}
