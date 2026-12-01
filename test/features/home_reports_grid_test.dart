import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/features/home/home_imports.dart';

import '../helpers/pump_app.dart';

void main() {
  tearDown(() async => GetIt.I.reset());

  for (final viewport in testViewports.entries) {
    for (final locale in const [Locale('en'), Locale('ar'), Locale('fr')]) {
      for (final scale in const [1.0, 1.25]) {
        testWidgets('${viewport.key} · ${locale.languageCode} · x$scale', (
          tester,
        ) async {
          await pumpApp(
            tester,
            const Scaffold(
              body: CustomScrollView(slivers: [HomeReportsGrid()]),
            ),
            size: viewport.value,
            locale: locale,
            textScale: scale,
          );
          await tester.pumpAndSettle();
          expect(takeLayoutErrors(tester), isEmpty);

          final cards = find.byType(HomeReportCard);
          final first = tester.getSize(cards.first);
          for (final e in cards.evaluate()) {
            expect(
              tester.getSize(find.byWidget(e.widget)).height,
              closeTo(first.height, 0.01),
              reason: 'every card has the same height',
            );
          }
          if (scale == 1.0 && viewport.value.width < 600) {
            expect(
              first.height,
              lessThanOrEqualTo(first.width / 2.5),
              reason: 'not taller than the old phone card',
            );
          }
          // ignore: avoid_print
          print(
            'HOMECARD ${viewport.key} ${locale.languageCode} x$scale '
            '${first.width.toStringAsFixed(0)}x${first.height.toStringAsFixed(1)}',
          );
        });
      }
    }
  }
}
