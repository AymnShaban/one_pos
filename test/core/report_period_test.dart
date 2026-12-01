import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/utils/report_period.dart';

const _screens = [
  'lib/features/main_reports/branch_profit_report/presentation/screens/branch_profit_screen.dart',
  'lib/features/main_reports/expense_analysis/presentation/screens/expense_analysis_filters_screen.dart',
  'lib/features/main_reports/invoices_profit/presentation/screens/invoice_profit_basic_filters_screen.dart',
  'lib/features/main_reports/item_movement_balance/presentation/screens/item_movement_balance_screen.dart',
  'lib/features/main_reports/item_profit_report/presentation/screens/item_profit_filters_screen.dart',
  'lib/features/main_reports/items_movement/presentation/screens/items_movement_report_screen.dart',
  'lib/features/main_reports/receipts_and_payments_movement_report/presentation/screens/receipts_and_payments_movement_report_filters_screen.dart',
  'lib/features/main_reports/revenue_analysis/presentation/screens/revenue_analysis_filters_screen.dart',
  'lib/features/customer_account_statement/presentation/screens/customer_account_statement_screen.dart',
];

void main() {
  tearDown(() => ReportPeriod.clock = DateTime.now);

  test('UI-004: the default period starts on January 1 and ends today', () {
    ReportPeriod.clock = () => DateTime(2026, 11, 25, 14, 30);
    expect(ReportPeriod.yearToDateStart(), DateTime(2026, 1, 1));
    expect(ReportPeriod.yearToDateEnd(), DateTime(2026, 11, 25, 14, 30));
  });

  test('UI-004: the period follows the calendar year automatically', () {
    ReportPeriod.clock = () => DateTime(2026, 12, 31, 23, 59);
    expect(ReportPeriod.yearToDateStart(), DateTime(2026, 1, 1));
    ReportPeriod.clock = () => DateTime(2027, 1, 1, 0, 1);
    expect(ReportPeriod.yearToDateStart(), DateTime(2027, 1, 1));
    expect(ReportPeriod.yearToDateEnd(), DateTime(2027, 1, 1, 0, 1));
  });

  test('UI-004: on January 1 the range is a single valid day', () {
    ReportPeriod.clock = () => DateTime(2026, 1, 1, 9);
    expect(
      ReportPeriod.yearToDateStart().isAfter(ReportPeriod.yearToDateEnd()),
      isFalse,
    );
  });

  test('UI-004: every report period filter uses the shared default', () {
    final monthStart = RegExp(r'DateTime\([^)]*now\.month, 1\)');
    final todayStart = RegExp(r'DateTime fromDate = DateTime\.now\(\);');
    for (final path in _screens) {
      final source = File(path).readAsStringSync();
      expect(source, contains('ReportPeriod.yearToDateStart()'), reason: path);
      expect(source, contains('ReportPeriod.yearToDateEnd()'), reason: path);
      expect(monthStart.hasMatch(source), isFalse, reason: path);
      expect(todayStart.hasMatch(source), isFalse, reason: path);
    }
  });
}
