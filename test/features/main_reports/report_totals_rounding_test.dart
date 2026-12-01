import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart';
import 'package:one_pos/features/main_reports/item_profit_report/item_profit_import.dart';
import 'package:one_pos/features/main_reports/live_sales_report/live_sales_report_imports.dart';

final _filters = DocumentReportFilters(
  fromDate: DateTime(2026, 11, 1),
  toDate: DateTime(2026, 11, 30),
);

String _fils(int fils) {
  final neg = fils < 0;
  final a = fils.abs();
  final whole = (a ~/ 1000).toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '${neg ? '-' : ''}$whole.${(a % 1000).toString().padLeft(3, '0')}';
}

SalesMovementsReportPage _page(int value, int cost, {String header = 'P'}) =>
    SalesMovementsReportPage(
      cardHeaderText: header,
      sumFinalValue: _fils(value),
      sumBliCost: _fils(cost),
      sumProfit: _fils(value - cost),
      sumQty: '1.000',
    );

Map<String, String> _totals(List<SalesMovementsReportPage> pages) {
  final data = LiveSalesDocumentData.from(pages, filters: _filters);
  return {for (final e in data.totals) e.label: e.value};
}

void main() {
  final value = 'live_sales_report.total_value'.tr();
  final cost = 'live_sales_report.total_cost'.tr();
  final profit = 'live_sales_report.total_profit'.tr();

  test('live sales total is the exact fils sum of the server pages', () {
    final rnd = Random(20261130);
    for (var round = 0; round < 40; round++) {
      final pages = <SalesMovementsReportPage>[];
      var v = 0, c = 0;
      final n = 1 + rnd.nextInt(60);
      for (var i = 0; i < n; i++) {
        final pv = rnd.nextInt(99999999) - (i % 7 == 0 ? 50000000 : 0);
        final pc = rnd.nextInt(80000000);
        v += pv;
        c += pc;
        pages.add(_page(pv, pc, header: 'P$i'));
      }
      final t = _totals(pages);
      expect(t[value], _fils(v), reason: 'round $round');
      expect(t[cost], _fils(c), reason: 'round $round');
      expect(t[profit], _fils(v - c), reason: 'round $round');
    }
  });

  test('thousand fils-sized pages do not drift in binary floating point', () {
    final pages = List.generate(1000, (i) => _page(1, 0, header: 'D$i'));
    expect(_totals(pages)[value], '1.000');
    final tenths = List.generate(30, (i) => _page(105, 100, header: 'T$i'));
    expect(_totals(tenths)[value], '3.150');
    expect(_totals(tenths)[profit], '0.150');
  });

  test('synthetic pages with the observed November totals sum exactly', () {
    final pages = [
      _page(200112, 130500, header: 'A'),
      _page(180113, 115011, header: 'B'),
      _page(150113, 100500, header: 'C'),
    ];
    final t = _totals(pages);
    expect(t[value], '530.338');
    expect(t[cost], '346.011');
    expect(t[profit], '184.327');
  });

  test('item profit shows the server totals without recomputing them', () {
    final r = ItemProfitResponseModel.fromJson(const {
      'totalValue': 530.336,
      'totalCost': 346.011,
      'totalProfit': 184.325,
      'totalQty': 290,
      'branchGroups': [
        {
          'totalValue': 530.336,
          'bills': [
            {
              'billValue': 1.606,
              'items': [
                {'total': 1.606, 'qty': 1, 'price': 1.606},
              ],
            },
          ],
        },
      ],
    });
    expect(r.totalValue.toStringAsFixed(3), '530.336');
    expect(r.totalProfit.toStringAsFixed(3), '184.325');
    expect(r.totalCost.toStringAsFixed(3), '346.011');
    expect(r.branchGroups.single.bills.single.billValue, 1.606);
  });
}
