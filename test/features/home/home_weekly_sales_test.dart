import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/home/home_imports.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('HomeWeeklySalesData.fromDailySales', () {
    test('maps exactly the last 7 days to their own totals', () {
      final data = HomeWeeklySalesData.fromDailySales(const [
        DailySaleEntry(day: 1, total: 999),
        DailySaleEntry(day: 20, total: 100),
        DailySaleEntry(day: 24, total: 400),
        DailySaleEntry(day: 26, total: 50),
      ], DateTime(2026, 11, 26, 15));

      expect(data.days, hasLength(7));
      expect(data.days.first.date, DateTime(2026, 11, 20));
      expect(data.days.last.date, DateTime(2026, 11, 26));
      expect([for (final d in data.days) d.total], [100, 0, 0, 0, 400, 0, 50]);
      expect(data.days.where((d) => d.isPeak).single.date.day, 24);
      expect(data.days.where((d) => d.isToday).single.date.day, 26);
      expect(data.days[4].ratio, 1);
      expect(data.days[0].ratio, 0.25);
    });

    test('previous-month days have no value instead of a guessed one', () {
      final data = HomeWeeklySalesData.fromDailySales(const [
        DailySaleEntry(day: 1, total: 10),
        DailySaleEntry(day: 2, total: 20),
        DailySaleEntry(day: 28, total: 70),
      ], DateTime(2026, 12, 2));

      expect(data.days, hasLength(7));
      expect(data.days.first.date, DateTime(2026, 11, 26));
      expect(
        [for (final d in data.days) d.total],
        [null, null, null, null, null, 10, 20],
      );
    });

    test('no feed data keeps the empty state', () {
      expect(
        HomeWeeklySalesData.fromDailySales(
          const [],
          DateTime(2026, 11, 26),
        ).isEmpty,
        isTrue,
      );
    });
  });

  for (final locale in const [Locale('ar'), Locale('en')]) {
    testWidgets('chart renders 7 bars, legend and today last ($locale)', (
      tester,
    ) async {
      final data = HomeWeeklySalesData.fromDailySales(const [
        DailySaleEntry(day: 20, total: 100),
        DailySaleEntry(day: 24, total: 400),
      ], DateTime(2026, 11, 26));
      await pumpApp(
        tester,
        Scaffold(
          body: SingleChildScrollView(child: HomeWeeklySalesCard(data: data)),
        ),
        locale: locale,
        size: const Size(320, 568),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(HomeWeeklySalesBar), findsNWidgets(7));
      expect(find.byType(HomeWeeklySalesLegendItem), findsNWidgets(3));

      final first = tester.getCenter(find.byType(HomeWeeklySalesBar).first);
      final last = tester.getCenter(find.byType(HomeWeeklySalesBar).last);
      if (locale.languageCode == 'ar') {
        expect(last.dx, lessThan(first.dx));
      } else {
        expect(last.dx, greaterThan(first.dx));
      }
    });
  }

  group('invoice counts', () {
    test('absent from the API → null, never derived from the amount', () {
      final entry = DailySaleEntry.fromJson(const {'day': 3, 'total': 250.5});
      expect(entry.invoiceCount, isNull);
      final data = HomeWeeklySalesData.fromDailySales([
        entry,
      ], DateTime(2026, 11, 3));
      expect(data.days.every((d) => d.invoiceCount == null), isTrue);
    });

    test('reported by the API → summed per day', () {
      final data = HomeWeeklySalesData.fromDailySales([
        DailySaleEntry.fromJson(const {
          'day': 26,
          'total': 90,
          'invoiceCount': 4,
        }),
        DailySaleEntry.fromJson(const {
          'day': 25,
          'total': 0,
          'invoiceCount': 0,
        }),
      ], DateTime(2026, 11, 26));
      expect(data.days.last.invoiceCount, 4);
      expect(data.days[5].invoiceCount, 0);
      expect(data.days[4].invoiceCount, isNull);
    });
  });

  group('bar tooltip', () {
    Future<void> pumpCard(
      WidgetTester tester,
      HomeWeeklySalesData data, {
      Locale locale = const Locale('en'),
    }) async {
      await pumpApp(
        tester,
        Scaffold(
          body: SingleChildScrollView(child: HomeWeeklySalesCard(data: data)),
        ),
        locale: locale,
        size: const Size(390, 1000),
      );
      await tester.pumpAndSettle();
    }

    final data = HomeWeeklySalesData.fromDailySales(const [
      DailySaleEntry(day: 20, total: 100),
      DailySaleEntry(day: 24, total: 400.5),
      DailySaleEntry(day: 26, total: 50, invoiceCount: 3),
    ], DateTime(2026, 11, 26));

    Finder bar(int i) => find.byType(HomeWeeklySalesBar).at(i);

    Future<void> tapBar(WidgetTester tester, int i) async {
      await tester.tap(bar(i));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
    }

    // Let the tap-triggered tooltip time out so no timer is left pending.
    Future<void> settleTooltip(WidgetTester tester) =>
        tester.pumpAndSettle(const Duration(seconds: 5));

    testWidgets('no permanent details panel; range is kept', (tester) async {
      await pumpCard(tester, data);
      expect(find.text('20 Nov – 26 Nov 2026'), findsOneWidget);
      expect(find.textContaining('November 2026'), findsNothing);
      expect(find.textContaining('Total sales'), findsNothing);
    });

    testWidgets('tap shows the tooltip for exactly that day', (tester) async {
      await pumpCard(tester, data);
      await tapBar(tester, 4);

      expect(find.textContaining('Tuesday'), findsOneWidget);
      expect(find.textContaining('24 November 2026'), findsOneWidget);
      expect(find.textContaining('400.50'), findsOneWidget);
      expect(
        find.textContaining('Sales invoices: Not available'),
        findsOneWidget,
      );
      expect(tester.widget<HomeWeeklySalesBar>(bar(4)).selected, isTrue);
      await settleTooltip(tester);
    });

    testWidgets('tapping another bar replaces the tooltip', (tester) async {
      await pumpCard(tester, data);
      await tapBar(tester, 4);
      expect(find.textContaining('24 November 2026'), findsOneWidget);

      await tapBar(tester, 6);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.textContaining('26 November 2026'), findsOneWidget);
      expect(find.textContaining('24 November 2026'), findsNothing);
      expect(find.textContaining('50.00'), findsOneWidget);
      expect(find.textContaining('Sales invoices: 3'), findsOneWidget);
      expect(tester.widget<HomeWeeklySalesBar>(bar(6)).selected, isTrue);
      expect(tester.widget<HomeWeeklySalesBar>(bar(4)).selected, isFalse);
      await settleTooltip(tester);
    });

    testWidgets('mouse hover shows it and leaving hides it', (tester) async {
      await pumpCard(tester, data);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await tester.pump();

      await mouse.moveTo(tester.getCenter(bar(2)));
      await tester.pumpAndSettle();
      expect(find.textContaining('22 November 2026'), findsOneWidget);

      await mouse.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      expect(find.textContaining('22 November 2026'), findsNothing);
    });

    testWidgets('a zero-sales day shows 0.00', (tester) async {
      await pumpCard(tester, data);
      await tapBar(tester, 1);
      expect(find.textContaining('Saturday'), findsOneWidget);
      expect(find.textContaining('0.00'), findsOneWidget);
      await settleTooltip(tester);
    });

    testWidgets('Arabic tooltip uses Arabic names', (tester) async {
      await pumpCard(tester, data, locale: const Locale('ar'));
      await tapBar(tester, 4);
      // The bar label is also the full Arabic day name, so match the
      // tooltip's "day name + full date" pair.
      expect(find.textContaining('الثلاثاء\n24 نوفمبر 2026'), findsOneWidget);
      expect(
        find.textContaining('عدد فواتير المبيعات: غير متوفر'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await settleTooltip(tester);
    });

    testWidgets('previous-month days say no data', (tester) async {
      final early = HomeWeeklySalesData.fromDailySales(const [
        DailySaleEntry(day: 1, total: 10),
      ], DateTime(2026, 12, 1));
      await pumpCard(tester, early);
      await tapBar(tester, 0);
      expect(find.textContaining('Total sales: No data'), findsOneWidget);
      await settleTooltip(tester);
    });
  });
}
