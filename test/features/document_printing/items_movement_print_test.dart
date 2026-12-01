import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart';
import 'package:one_pos/features/main_reports/items_movement/items_movement_import.dart';
import 'package:one_pos/features/main_reports/items_movement/presentation/printing/item_movement_print_job.dart';

import 'report_print_test_kit.dart';

ItemMovementResponseModel report(int items, {int rows = 3, double qty = 5}) =>
    ItemMovementResponseModel.fromJson({
      'success': true,
      'items': List.generate(
        items,
        (i) => {
          'materialId': 'M-$i',
          'materialName': 'زيت محركات صناعي عالي الجودة عبوة كبيرة $i',
          'totalInQty': qty * rows,
          'totalOutQty': 2.5,
          'finalBalance': qty * rows - 2.5,
          'maxPurchase': 12.5,
          'avgSell': 15.75,
          'rows': List.generate(
            rows,
            (r) => {
              'date': '2026-02-0${r % 9 + 1}T00:00:00',
              'billName': 'فاتورة مشتريات',
              'number': 300 + r,
              'qty1': qty,
              'qty2': r == 0 ? 2.5 : 0,
              'store': 'المستودع الرئيسي',
              'customer': 'مورد $r',
              'isPosted': r.isEven,
            },
          ),
        },
      ),
    });

final filters = DocumentReportFilters(
  fromDate: DateTime(2026, 1, 1),
  toDate: DateTime(2026, 3, 31),
  entries: const [DocumentFilterEntry(label: 'Product', value: 'زيت')],
);

void main() {
  group('data accuracy', () {
    test('summary uses the screen totals', () {
      final d = ItemMovementPrintJob.data(report(2), filters);
      expect(d.summary.map((s) => s.value), ['2', '30.000', '5.000', '25.000']);
    });

    test('rows keep in, out and the per-row balance shown on the tile', () {
      final d = ItemMovementPrintJob.data(report(1), filters);
      final row = d.items.single.rows.first;
      expect(row[0], startsWith('فاتورة مشتريات #300'));
      expect(row.sublist(3), ['5.000', '2.500', '2.500']);
      expect(d.items.single.code, 'M-0');
    });

    test('filters list only enabled options', () {
      final f = ItemMovementPrintJob.capture(
        isAr: true,
        fromDate: DateTime(2026),
        toDate: DateTime(2026, 2),
        sources: const ['مبيعات'],
        options: const {'show_serials': true, 'arabic': false},
      );
      expect(f.entries.length, 2);
    });
  });

  layoutMatrix(
    'items movement',
    (doc) => ItemMovementPrintJob.build(
      doc,
      report: report(4, rows: 25, qty: 123456789.125),
      filters: filters,
    ),
    expectText: '2.500',
  );

  screenPrintChecks(
    'Items Movement',
    PrintableDocumentType.itemsMovementReport,
    (auto) => ItemMovementDetailsScreen(
      reportData: report(2),
      fromDate: DateTime(2026, 1, 1),
      toDate: DateTime(2026, 3, 31),
      filters: filters,
      autoPrint: auto,
    ),
  );
}
