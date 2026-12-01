import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';

import 'invoice_print_engine_test.dart' show Harness;

final bool _enabled = Platform.environment['ONEPOS_BENCH'] == '1';

InvoiceDetailsModel bigInvoice(int items) => InvoiceDetailsModel(
  invoiceId: 7,
  invoiceNo: 10316,
  invoiceDate: DateTime(2026, 11, 19, 10, 45),
  invoiceTypeId: 1,
  customerName: 'Jane',
  totalValue: items * 3.5,
  totalDiscount: 0,
  finalValue: items * 3.5,
  currencySymbol: 'KWD',
  items: [
    for (var i = 0; i < items; i++)
      InvoiceDetailsItem(
        productArName: 'منتج رقم $i بوصف طويل نسبيا',
        productEnName: 'Product number $i with a fairly long name',
        quantity: 1,
        price: 3.5,
        totalValue: 3.5,
      ),
  ],
  payWays: [
    InvoiceDetailsPayWay(
      localValue: items * 3.5,
      payWayName: 'نقدي',
      payWayEnName: 'Cash',
    ),
  ],
);

Future<(T, int, int)> measure<T>(Future<T> Function() op) async {
  var last = DateTime.now().microsecondsSinceEpoch;
  var maxGap = 0;
  final timer = Timer.periodic(const Duration(milliseconds: 1), (_) {
    final now = DateTime.now().microsecondsSinceEpoch;
    if (now - last > maxGap) maxGap = now - last;
    last = now;
  });
  final sw = Stopwatch()..start();
  final result = await op();
  sw.stop();
  final now = DateTime.now().microsecondsSinceEpoch;
  if (now - last > maxGap) maxGap = now - last;
  timer.cancel();
  return (result, sw.elapsedMilliseconds, maxGap ~/ 1000);
}

int rssMb() => ProcessInfo.currentRss ~/ (1024 * 1024);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final count in [5, 200]) {
    testWidgets('benchmark $count items', skip: !_enabled, (tester) async {
      final h = Harness();
      await h.designAndSave(ReceiptPaperWidth.mm80);
      final job = h.engine.prepare(bigInvoice(count), isAr: false);
      final key = GlobalKey();
      final rss0 = rssMb();

      final layout = Stopwatch()..start();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                ReceiptPrintSurface(boundaryKey: key, job: job, isAr: false),
              ],
            ),
          ),
        ),
      );
      layout.stop();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;

      final capture = (await tester.runAsync(
        () => measure(
          () => InvoicePrintEngine.captureBoundary(boundary, job.paper),
        ),
      ))!;
      final raster = capture.$1!;
      final rssCapture = rssMb();

      final pdfRoll = (await tester.runAsync(
        () => measure(() => InvoicePrintEngine.pdf(raster, job.paper)),
      ))!;
      final pdfA4 = (await tester.runAsync(
        () =>
            measure(() => InvoicePrintEngine.pdf(raster, ReceiptPaperWidth.a4)),
      ))!;
      final esc = (await tester.runAsync(
        () => measure(() => InvoicePrintEngine.escPos(raster, job)),
      ))!;
      final rssEnd = rssMb();

      // ignore: avoid_print
      print(
        'BENCH items=$count heightPx=${raster.heightPx} '
        'layoutPaint=${layout.elapsedMilliseconds}ms '
        'capture=${capture.$2}ms(stall ${capture.$3}ms) '
        'pdfRoll=${pdfRoll.$2}ms(stall ${pdfRoll.$3}ms, ${pdfRoll.$1.pageCount}p) '
        'pdfA4=${pdfA4.$2}ms(stall ${pdfA4.$3}ms, ${pdfA4.$1.pageCount}p) '
        'escPos=${esc.$2}ms(stall ${esc.$3}ms, ${esc.$1!.length}B) '
        'rss=${rss0}MB->${rssCapture}MB->${rssEnd}MB',
      );
      expect(raster.heightPx, greaterThan(0));
      expect(ui.ImageByteFormat.png, isNotNull);
    });
  }
}
