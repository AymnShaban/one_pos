import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart';
import 'package:one_pos/features/main_reports/item_movement_balance/item_movement_balance_import.dart';
import 'package:one_pos/features/main_reports/item_movement_balance/presentation/printing/item_balance_print_job.dart';

import 'report_print_test_kit.dart';

ItemMovementBalanceResponseModel report(int items, {double q = 10}) =>
    ItemMovementBalanceResponseModel.fromJson({
      'success': true,
      'rows': [
        {'isGroupHeader': true, 'groupName': 'مواد غذائية'},
        ...List.generate(
          items,
          (i) => {
            'mtid': 'M$i',
            'mtName': 'سكر أبيض ناعم كيس خمسين كيلو جرام $i',
            'mtEName': 'Fine white sugar 50kg bag $i',
            'barcode': '62810000$i',
            'bRasid': q,
            'matEnt': 5,
            'matOut': 2,
            'afRasid': q + 3,
            'bCost': 1.25,
            'bTotal': q * 1.25,
            'matTotal': (q + 3) * 1.25,
          },
        ),
      ],
    });

final filters = DocumentReportFilters(
  fromDate: DateTime(2026, 1, 1),
  toDate: DateTime(2026, 3, 31),
);

void main() {
  group('data accuracy', () {
    test('summary skips group headers like the screen totals', () {
      final d = ItemBalancePrintJob.data(report(3), filters, isAr: true);
      expect(d.summary.map((s) => s.value), [
        '3',
        '30.00',
        '15.00',
        '6.00',
        '39.00',
      ]);
      expect(d.lines.first.isGroup, isTrue);
    });

    test('item rows keep quantities, costs and totals', () {
      final d = ItemBalancePrintJob.data(report(1), filters, isAr: false);
      final item = d.lines[1];
      expect(item.name, startsWith('Fine white sugar'));
      expect(item.quantities, ['10.00', '5.00', '2.00', '13.00']);
      expect(item.totals.last, '16.25');
    });

    test('a report with only group headers counts as empty', () {
      final d = ItemBalancePrintJob.data(report(0), filters, isAr: true);
      expect(d.isEmpty, isTrue);
    });
  });

  layoutMatrix(
    'item balance',
    (doc) => ItemBalancePrintJob.build(
      doc,
      report: report(30, q: 98765432.5),
      filters: filters,
    ),
    expectText: '2.00',
  );

  screenPrintChecks(
    'Item Stock Balance',
    PrintableDocumentType.itemBalanceReport,
    (auto) => ItemMovementBalanceDetailsScreen(
      reportData: report(2),
      fromDate: DateTime(2026, 1, 1),
      toDate: DateTime(2026, 3, 31),
      filters: filters,
      autoPrint: auto,
    ),
  );
}
