import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart';
import 'package:one_pos/features/main_reports/expense_analysis/data/models/expense_report_response_model.dart';
import 'package:one_pos/features/main_reports/expense_analysis/presentation/printing/expense_print_job.dart';
import 'package:one_pos/features/main_reports/expense_analysis/presentation/screens/expense_analysis_results_screen.dart';
import 'package:one_pos/features/main_reports/revenue_analysis/data/models/revenue_report_response_model.dart';
import 'package:one_pos/features/main_reports/revenue_analysis/presentation/printing/revenue_print_job.dart';
import 'package:one_pos/features/main_reports/revenue_analysis/presentation/screens/revenue_analysis_results_screen.dart';

import 'report_print_test_kit.dart';

const months = {'2026-01': 1500.256, '2026-02': 0.0, '2026-03': 987654321.5};

ExpenseReportResponseModel expenses(int n, {bool small = false}) =>
    ExpenseReportResponseModel(
      accounts: List.generate(
        n,
        (i) => ExpenseAccountReportModel(
          accountName: 'مصروفات الصيانة الدورية للفروع والمستودعات $i',
          periodValues: const {'2026-01': 100.5, '2026-03': 50.25},
          total: 150.75,
        ),
      ),
      monthlyTotals: small ? const {'2026-01': 150.75} : months,
      grandTotal: small ? 150.75 : 987655821.756,
    );

RevenueReportResponseModel revenues(int n, {bool small = false}) =>
    RevenueReportResponseModel(
      accounts: List.generate(
        n,
        (i) => RevenueAccountReportModel(
          accountName: 'إيرادات المبيعات $i',
          periodValues: const {'2026-01': 100.5, '2026-03': 50.25},
          total: 150.75,
        ),
      ),
      monthlyTotals: small ? const {'2026-01': 150.75} : months,
      grandTotal: small ? 150.75 : 987655821.756,
    );

final filters = DocumentReportFilters(
  fromDate: DateTime(2026, 1, 1),
  toDate: DateTime(2026, 3, 31),
);

void main() {
  group('expense data accuracy', () {
    test('all accounts are printed even though the screen pages them', () {
      final d = ExpensePrintJob.data(expenses(9), filters);
      expect(d.accounts.length, 9);
      expect(d.grandTotal, '987,655,821.756');
    });

    test('every month of the report is listed per account like the card', () {
      final d = ExpensePrintJob.data(expenses(1), filters);
      expect(d.accounts.single.months.map((m) => m.value), [
        '100.500',
        '0.000',
        '50.250',
      ]);
      expect(d.monthlyTotals.length, 3);
    });
  });

  group('revenue data accuracy', () {
    test('uses the screen two-decimal formatting', () {
      final d = RevenuePrintJob.data(revenues(2), filters);
      expect(d.grandTotal, '987,655,821.76');
      expect(d.accounts.first.months.map((m) => m.value), ['100.50', '50.25']);
    });

    test('filters list the account, period type and cost-center option', () {
      final f = RevenuePrintJob.filters(
        fromDate: DateTime(2026),
        toDate: DateTime(2026, 2),
        accountName: 'الإيرادات',
        periodType: 'monthly',
        detailedCostCenters: true,
      );
      expect(f.entries.first.value, 'الإيرادات');
      expect(f.entries.length, 3);
    });

    test('empty results never auto print', () {
      final job = RevenuePrintJob.build(
        kitContext(ReceiptPaperWidth.mm80),
        report: revenues(0),
        filters: filters,
      );
      expect(job.isEmpty, isTrue);
    });
  });

  layoutMatrix(
    'expense',
    (doc) => ExpensePrintJob.build(doc, report: expenses(30), filters: filters),
    expectText: '987,655,821.756',
  );

  layoutMatrix(
    'revenue',
    (doc) => RevenuePrintJob.build(doc, report: revenues(30), filters: filters),
    expectText: '987,655,821.76',
  );

  screenPrintChecks(
    'Expense Analysis',
    PrintableDocumentType.expenseAnalysisReport,
    (auto) => ExpenseAnalysisResultsScreen(
      reportData: expenses(2, small: true),
      filters: filters,
      autoPrint: auto,
    ),
  );

  screenPrintChecks(
    'Revenue Analysis',
    PrintableDocumentType.revenueAnalysisReport,
    (auto) => RevenueAnalysisResultsScreen(
      reportData: revenues(2, small: true),
      filters: filters,
      autoPrint: auto,
    ),
  );
}
