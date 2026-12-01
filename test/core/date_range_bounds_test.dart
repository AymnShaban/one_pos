import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/utils/date_range_bounds.dart';
import 'package:one_pos/features/main_reports/shared/presentation/widgets/report_date_range_fields.dart';
import 'package:one_pos/features/main_reports/shared/presentation/widgets/report_period_tiles.dart';

import '../helpers/pump_app.dart';

void main() {
  tearDown(() async => GetIt.I.reset());

  group('DateRangeBounds', () {
    final from = DateTime(2026, 3, 10, 15, 30);
    final to = DateTime(2026, 3, 20, 8);

    test('the start date cannot be picked after the end date', () {
      expect(DateRangeBounds.lastForFrom(to: to), DateTime(2026, 3, 20));
      expect(
        DateRangeBounds.lastForFrom(to: to, lastDate: DateTime(2026, 3, 15)),
        DateTime(2026, 3, 15),
      );
    });

    test('the end date cannot be picked before the start date', () {
      expect(DateRangeBounds.firstForTo(from: from), DateTime(2026, 3, 10));
      expect(
        DateRangeBounds.firstForTo(
          from: from,
          firstDate: DateTime(2026, 3, 12),
        ),
        DateTime(2026, 3, 12),
      );
    });

    test('a same-day range is valid, a reversed range is not', () {
      expect(DateRangeBounds.isValid(from, from), isTrue);
      expect(DateRangeBounds.isValid(from, to), isTrue);
      expect(DateRangeBounds.isValid(to, from), isFalse);
    });
  });

  testWidgets('UI-017: report range pickers are bounded by the other date', (
    tester,
  ) async {
    await pumpApp(
      tester,
      Scaffold(
        body: ReportDateRangeRow(
          fromDate: DateTime(2026, 3, 10),
          toDate: DateTime(2026, 3, 20),
          onFromChanged: (_) {},
          onToChanged: (_) {},
        ),
      ),
    );

    await tester.tap(
      find.descendant(
        of: find.byType(ReportDateField).first,
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<DatePickerDialog>(find.byType(DatePickerDialog)).lastDate,
      DateTime(2026, 3, 20),
    );
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(ReportDateField).last,
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<DatePickerDialog>(find.byType(DatePickerDialog)).firstDate,
      DateTime(2026, 3, 10),
    );
  });

  testWidgets(
    'UI-017: period tiles used by profit and voucher filters are bounded',
    (tester) async {
      await pumpApp(
        tester,
        Scaffold(
          body: ReportPeriodTiles(
            fromDate: DateTime(2026, 4, 5),
            toDate: DateTime(2026, 4, 25),
            onFromDateChanged: (_) {},
            onToDateChanged: (_) {},
          ),
        ),
      );

      await tester.tap(find.byType(InkWell).first);
      await tester.pumpAndSettle();
      expect(
        tester.widget<DatePickerDialog>(find.byType(DatePickerDialog)).lastDate,
        DateTime(2026, 4, 25),
      );
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(InkWell).last);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<DatePickerDialog>(find.byType(DatePickerDialog))
            .firstDate,
        DateTime(2026, 4, 5),
      );
    },
  );
}
