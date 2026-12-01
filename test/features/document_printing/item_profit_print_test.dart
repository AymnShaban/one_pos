import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart';
import 'package:one_pos/features/main_reports/item_profit_report/item_profit_import.dart';
import 'package:one_pos/features/main_reports/item_profit_report/presentation/printing/item_profit_document_data.dart';
import 'package:one_pos/features/main_reports/item_profit_report/presentation/printing/item_profit_print_job.dart';

import 'report_print_test_kit.dart';

Map<String, dynamic> item(int i, {double price = 12.5}) => {
  'matName': 'صنف تجريبي بإسم طويل جداً للتأكد من الالتفاف $i',
  'matEName': 'Long test item name to verify wrapping $i',
  'qty': 2,
  'unit': 'كرتون',
  'price': price,
  'total': price * 2,
  'discount': 0.5,
  'costPrice': price - 2,
  'profit': 4.5,
  'notes': i == 0 ? 'ملاحظة' : '',
};

ItemProfitResponseModel report(int bills, {double price = 12.5}) =>
    ItemProfitResponseModel.fromJson({
      'startDate': '2026-01-01',
      'endDate': '2026-06-30',
      'totalQty': 2.0 * bills * 3,
      'totalValue': price * 6 * bills,
      'totalCost': 1000.25,
      'totalProfit': 777.125,
      'branchGroups': [
        {
          'branchName': 'Main',
          'bills': List.generate(
            bills,
            (b) => {
              'blNo': 900 + b,
              'dateDisplay': '2026-02-0${b % 9 + 1}',
              'isReturn': b == 1,
              'customerName': b == 2 ? '' : 'عميل $b',
              'billValue': price * 6,
              'items': List.generate(3, (i) => item(i, price: price)),
            },
          ),
        },
      ],
    });

final filters = DocumentReportFilters(
  fromDate: DateTime(2026, 1, 1),
  toDate: DateTime(2026, 6, 30),
);

void main() {
  group('data accuracy', () {
    test('summary mirrors the KPI grid', () {
      final data = ItemProfitDocumentData.from(
        report(2),
        filters: filters,
        isAr: true,
      );
      expect(data.summary.map((s) => s.value), [
        '150.000',
        '1,000.250',
        '12.000',
        '777.125',
      ]);
    });

    test('bills keep order, return flag, missing customer and items', () {
      final data = ItemProfitDocumentData.from(
        report(3),
        filters: filters,
        isAr: false,
      );
      expect(data.bills.map((b) => b.number), ['900', '901', '902']);
      expect(data.bills[1].kind, 'return');
      expect(data.bills[2].customer, 'without_customer');
      expect(data.bills.first.items.first.name, startsWith('Long test item'));
      expect(data.bills.first.items.first.quantity, '2.000 كرتون');
    });

    test('empty results never auto print', () {
      final job = ItemProfitPrintJob.build(
        kitContext(ReceiptPaperWidth.mm80),
        report: report(0),
        filters: filters,
      );
      expect(job.isEmpty, isTrue);
    });
  });

  layoutMatrix(
    'item profit',
    (doc) => ItemProfitPrintJob.build(
      doc,
      report: report(20, price: 98765432.5),
      filters: filters,
    ),
    expectText: '777.125',
  );

  screenPrintChecks(
    'Invoice Items Profit',
    PrintableDocumentType.itemProfitReport,
    (auto) => ItemProfitResultsScreen(
      reportData: report(2),
      filters: filters,
      autoPrint: auto,
    ),
  );
}
