import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/constants/app_assets.dart';
import 'package:one_pos/features/home/home_imports.dart';

import '../../helpers/pump_app.dart';

const _audited = [
  'report_filter_layout',
  'gradient_app_bar',
  'filter_widgets',
  'branch_profit_bar_chart',
  'mini_charts',
  'daily_sales_section',
  'kpi_grid',
  'statement_transaction_card',
  'report_results_widgets',
  'item_profit_results_screen',
  'home_report_card',
  'ranch_selection_section',
];

Future<Rect> _badgeRelativeToIcon(WidgetTester tester, Locale locale) async {
  await pumpApp(
    tester,
    Scaffold(
      body: Center(
        child: SizedBox(
          width: 200,
          height: 90,
          child: HomeReportCard(
            title: 'Live',
            subtitle: 'now',
            icon: AppAssets.firstname,
            color: Colors.blue,
            onTap: () {},
            highlight: true,
          ),
        ),
      ),
    ),
    locale: locale,
  );
  await tester.pump();
  final icon = tester.getRect(find.byType(SvgPicture).first);
  final badge = tester.getRect(
    find
        .descendant(
          of: find.byType(PositionedDirectional),
          matching: find.byType(Container),
        )
        .first,
  );
  return badge.shift(-icon.center);
}

void main() {
  tearDown(() async => GetIt.I.reset());

  test('UI-012: audited files use directional layout APIs', () {
    final hardcoded = RegExp(
      r'EdgeInsets\.only\((left|right):|Alignment\.(center|top|bottom)(Left|Right)\b(?!.*begin)|TextAlign\.(left|right)|Positioned\(\s*(left|right):',
    );
    for (final name in _audited) {
      final file = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .firstWhere((f) => f.path.endsWith('$name.dart'));
      final lines = file
          .readAsLinesSync()
          .where((l) => hardcoded.hasMatch(l))
          .where((l) => !l.contains('begin:') && !l.contains('end:'))
          .toList();
      expect(lines, isEmpty, reason: file.path);
    }
  });

  testWidgets('UI-012: the live badge is on the trailing side in LTR', (
    tester,
  ) async {
    final ltr = await _badgeRelativeToIcon(tester, const Locale('en'));
    expect(
      Directionality.of(tester.element(find.byType(HomeReportCard))),
      TextDirection.ltr,
    );
    expect(ltr.center.dx, greaterThan(0));
  });

  testWidgets('UI-012: the live badge is on the trailing side in RTL', (
    tester,
  ) async {
    final rtl = await _badgeRelativeToIcon(tester, const Locale('ar'));
    expect(
      Directionality.of(tester.element(find.byType(HomeReportCard))),
      TextDirection.rtl,
    );
    expect(rtl.center.dx, lessThan(0));
  });
}
