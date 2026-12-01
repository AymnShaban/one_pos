import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart';
import 'package:one_pos/features/main_reports/invoices_profit/invoice_profit_imports.dart';
import 'package:one_pos/features/main_reports/invoices_profit/presentation/printing/invoice_profit_document_data.dart';
import 'package:one_pos/features/main_reports/invoices_profit/presentation/printing/invoice_profit_print_job.dart';

import 'report_print_test_kit.dart';

Map<String, dynamic> invoiceJson(int i) => {
  'blNo': 7000 + i,
  'dateDisplay': '2026-03-${(i % 27 + 1).toString().padLeft(2, '0')}',
  'billType': 'فاتورة مبيعات نقدية',
  'acName': 'مؤسسة النور للتجارة والتوزيع والمقاولات العامة $i',
  'acEName': 'Al Noor trading, distribution and contracting $i',
  'total': 123456789.125,
  'cost': 100000000,
  'benifit': 23456789.125,
  'disc': 10.5,
  'extra': 0,
  'netValue': 123456778.625,
  'final': i.isEven ? 23456778.625 : -15.25,
  'costProfitsPercentage': '23.45%',
  'isReturn': i == 1,
};

InvoiceProfitResponseModel report(int n) =>
    InvoiceProfitResponseModel.fromJson({
      'rows': List.generate(n, invoiceJson),
      'totalSum': 123456789.125 * n,
      'costSum': 100000000.0 * n,
      'benifitSum': 23456789.125 * n,
      'finalSum': 999.5,
    });

InvoiceProfitResponseModel screenReport() =>
    InvoiceProfitResponseModel.fromJson({
      'rows': [
        {
          'blNo': 12,
          'dateDisplay': '2026-03-01',
          'billType': 'مبيعات',
          'acName': 'نقدي',
          'total': 1250.5,
          'cost': 900,
          'benifit': 350.5,
          'final': 340,
        },
      ],
      'totalSum': 1250.5,
      'costSum': 900,
      'benifitSum': 350.5,
      'finalSum': 340,
    });

final filters = DocumentReportFilters(
  fromDate: DateTime(2026, 1, 1),
  toDate: DateTime(2026, 12, 31),
  entries: const [DocumentFilterEntry(label: 'Branch', value: 'Main')],
);

void main() {
  group('data accuracy', () {
    test('summary mirrors the screen KPIs', () {
      final data = InvoiceProfitDocumentData.from(
        report(2),
        filters: filters,
        isAr: true,
      );
      expect(data.summary.map((s) => s.value), [
        '246,913,578.250',
        '200,000,000.000',
        '46,913,578.250',
        '999.500',
      ]);
    });

    test('lines keep invoice values, return flag and loss marking', () {
      final data = InvoiceProfitDocumentData.from(
        report(2),
        filters: filters,
        isAr: false,
      );
      expect(data.lines[0].number, '7000');
      expect(data.lines[0].customer, startsWith('Al Noor'));
      expect(data.lines[1].isReturn, isTrue);
      expect(data.lines[1].isLoss, isTrue);
      expect(data.lines[0].cost, '100,000,000.000');
    });

    test('invoice dates come from the rows, period from filters', () {
      final data = InvoiceProfitDocumentData.from(
        report(3),
        filters: filters,
        isAr: true,
      );
      expect(data.invoiceDates, '2026-03-01 - 2026-03-03');
      expect(data.filters.period, '01-01-2026 - 31-12-2026');
    });

    test('empty results never auto print', () {
      final job = InvoiceProfitPrintJob.build(
        kitContext(ReceiptPaperWidth.mm80),
        report: report(0),
        filters: filters,
      );
      expect(job.isEmpty, isTrue);
    });
  });

  layoutMatrix(
    'invoice profit',
    (doc) =>
        InvoiceProfitPrintJob.build(doc, report: report(40), filters: filters),
    expectText: '999.500',
  );

  screenPrintChecks(
    'Invoice Profit',
    PrintableDocumentType.invoiceProfitReport,
    (auto) => InvoiceProfitResultsScreen(
      reportData: screenReport(),
      filters: filters,
      autoPrint: auto,
    ),
  );
}
