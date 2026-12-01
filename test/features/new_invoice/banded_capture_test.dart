import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';

import 'invoice_print_engine_test.dart' show Harness;
import 'print_performance_benchmark_test.dart' show bigInvoice;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('banded capture equals a single capture (no seams)', (
    tester,
  ) async {
    final h = Harness();
    await h.designAndSave(ReceiptPaperWidth.mm80);
    final job = h.engine.prepare(bigInvoice(40), isAr: false);
    final key = GlobalKey();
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
    final boundary = key.currentContext!.findRenderObject()!;
    expect(
      boundary,
      isA<RenderReceiptCaptureBoundary>(),
      reason: 'the print surface must use the band-capable boundary',
    );

    final (single, banded) = (await tester.runAsync(() async {
      final b = boundary as RenderRepaintBoundary;
      final one = await InvoicePrintEngine.captureBoundary(
        b,
        job.paper,
        bandPx: 1 << 30,
      );
      final many = await InvoicePrintEngine.captureBoundary(
        b,
        job.paper,
        bandPx: 512,
      );
      return (one!, many!);
    }))!;

    expect(
      single.heightPx,
      greaterThan(512 * 3),
      reason: 'the receipt must actually span several bands',
    );
    expect(banded.widthPx, single.widthPx);
    expect(banded.heightPx, single.heightPx);

    final a = img.decodePng(single.png)!;
    final b = img.decodePng(banded.png)!;
    var differing = 0;
    for (var y = 0; y < a.height; y++) {
      for (var x = 0; x < a.width; x++) {
        final p = a.getPixel(x, y), q = b.getPixel(x, y);
        if ((p.r - q.r).abs() > 2 ||
            (p.g - q.g).abs() > 2 ||
            (p.b - q.b).abs() > 2) {
          differing++;
        }
      }
    }
    expect(differing, 0, reason: 'stitched bands must match pixel for pixel');
  });
}
