import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart';
import 'package:one_pos/features/main_reports/branch_profit_report/branch_profit_import.dart';
import 'package:one_pos/features/main_reports/branch_profit_report/presentation/printing/branch_profit_document_data.dart';
import 'package:one_pos/features/main_reports/branch_profit_report/presentation/printing/branch_profit_print_job.dart';
import 'package:one_pos/features/main_reports/branch_profit_report/presentation/screens/branch_profit_results_screen.dart';

import 'report_print_test_kit.dart';

RowModel row(int i, {double net = 1250.5}) => RowModel(
  branchName: 'فرع رقم $i للتجارة العامة',
  branchEName: 'Branch number $i general trading',
  periodLabel: '2026/${i % 12 + 1}',
  totalSales: 987654321.125,
  cost: 500000,
  benifit: 487654321.125,
  expended: 12345.75,
  netProfit: net,
);

BranchProfitResponseModel rowsReport(int n) => BranchProfitResponseModel(
  rows: List.generate(n, (i) => row(i, net: i.isEven ? 1250.5 : -320.25)),
  totalSales: 987654321.125 * n,
  totalCost: 500000.0 * n,
  totalExpended: 12345.75 * n,
  totalNetProfit: 930.25 * n,
);

const analysisReport = BranchProfitResponseModel(
  analysisRows: [
    AnalysisRow(label: 'الإيرادات', isHeader: true, credit: 1000, debit: 0),
    AnalysisRow(
      label: 'المبيعات',
      periodLabel: '2026/1',
      credit: 800,
      debit: 150,
    ),
  ],
);

final filters = DocumentReportFilters(
  fromDate: DateTime(2026, 1, 1),
  toDate: DateTime(2026, 6, 30),
  entries: const [DocumentFilterEntry(label: 'Branch', value: 'All')],
);

void main() {
  group('data accuracy', () {
    test('summary uses the screen totals and formatters', () {
      final data = BranchProfitDocumentData.from(
        rowsReport(2),
        filters: filters,
        isAr: true,
      );
      expect(data.summary.first.value, '1,860.500');
      expect(data.summary[1].value, '1,975,308,642');
      expect(data.lines.length, 2);
      expect(data.lines.first.net, '1,250.500');
      expect(data.lines[1].isLoss, isTrue);
    });

    test('branch names follow the language', () {
      final ar = BranchProfitDocumentData.from(
        rowsReport(1),
        filters: filters,
        isAr: true,
      );
      final en = BranchProfitDocumentData.from(
        rowsReport(1),
        filters: filters,
        isAr: false,
      );
      expect(ar.lines.single.name, startsWith('فرع'));
      expect(en.lines.single.name, startsWith('Branch number'));
    });

    test('analysis-only results use the analysis totals and rows', () {
      final data = BranchProfitDocumentData.from(
        analysisReport,
        filters: filters,
        isAr: true,
      );
      expect(data.lines, isEmpty);
      expect(data.analysis.length, 2);
      expect(data.summary.first.value, '1,650.000');
      expect(data.analysis[1].balance, '650.000');
    });

    test('empty results are flagged so they never auto print', () {
      final job = BranchProfitPrintJob.build(
        kitContext(ReceiptPaperWidth.mm80),
        report: const BranchProfitResponseModel(),
        filters: filters,
      );
      expect(job.isEmpty, isTrue);
    });
  });

  layoutMatrix(
    'branch rows',
    (doc) => BranchProfitPrintJob.build(
      doc,
      report: rowsReport(25),
      filters: filters,
    ),
    expectText: '1,250.500',
  );

  layoutMatrix(
    'analysis rows',
    (doc) => BranchProfitPrintJob.build(
      doc,
      report: analysisReport,
      filters: filters,
    ),
    expectText: '650.000',
  );

  screenPrintChecks(
    'Branch Profit',
    PrintableDocumentType.branchProfitReport,
    (auto) => BranchProfitResultsScreen(
      data: rowsReport(3),
      fromDate: DateTime(2026, 1, 1),
      toDate: DateTime(2026, 6, 30),
      filters: filters,
      autoPrint: auto,
    ),
  );
}
