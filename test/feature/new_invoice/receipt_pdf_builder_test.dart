import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:one_pos/feature/main/new_invoice/new_invoice_imports.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_template.dart';
import 'package:pdf/pdf.dart';

const mm = PdfPageFormat.mm;

/// A white raster with a black band every [lineEvery] rows (simulated text).
img.Image raster(int w, int h, {int lineEvery = 40, int lineH = 24}) {
  final im = img.Image(width: w, height: h, numChannels: 3);
  img.fill(im, color: img.ColorRgb8(255, 255, 255));
  for (var y = 0; y < h; y += lineEvery) {
    img.fillRect(im,
        x1: 0, y1: y, x2: w - 1, y2: y + lineH - 1, color: img.ColorRgb8(0, 0, 0));
  }
  return im;
}

void main() {
  group('Paper geometry table (single source of truth)', () {
    test('every paper is laid out at 8 dots/mm and fits its page', () {
      for (final p in ReceiptPaperWidth.values) {
        expect(p.contentWidthMm, p.dots / 8);
        expect(p.contentWidthMm + 2 * p.marginMm,
            lessThanOrEqualTo(p.paperWidthMm));
      }
      expect(ReceiptPaperWidth.mm58.contentWidthMm, 48);
      expect(ReceiptPaperWidth.mm72.contentWidthMm, 64);
      expect(ReceiptPaperWidth.mm80.contentWidthMm, 72);
      expect(ReceiptPaperWidth.a4.contentWidthMm, 190); // 210 − 2 × 10 mm
    });

    test('rolls are thermal with 1:1 raster; A4 is a sheet', () {
      for (final p in [
        ReceiptPaperWidth.mm58,
        ReceiptPaperWidth.mm72,
        ReceiptPaperWidth.mm80,
      ]) {
        expect(p.isRoll && p.isThermal, isTrue);
        expect(p.rasterScale, 1.0);
        expect(ReceiptBuilder.escPosPaper(p), isNotNull);
      }
      expect(ReceiptPaperWidth.a4.isRoll, isFalse);
      expect(ReceiptBuilder.escPosPaper(ReceiptPaperWidth.a4), isNull);
    });

    test('saved layouts from before 72 mm / A4 existed still decode', () {
      expect(ReceiptPaperWidth.fromName('mm58'), ReceiptPaperWidth.mm58);
      expect(ReceiptPaperWidth.fromName('mm80'), ReceiptPaperWidth.mm80);
      expect(ReceiptPaperWidth.fromName('a4'), ReceiptPaperWidth.a4);
      expect(ReceiptPaperWidth.fromName(null), ReceiptPaperWidth.mm80);
    });
  });

  group('ReceiptPdfBuilder.pageFormat', () {
    for (final (paper, paperMm) in [
      (ReceiptPaperWidth.mm58, 58.0),
      (ReceiptPaperWidth.mm72, 72.0),
      (ReceiptPaperWidth.mm80, 80.0),
    ]) {
      test('${paper.name}: roll width × content height, no margins', () {
        final f = ReceiptPdfBuilder.pageFormat(paper,
            widthPx: paper.dots, heightPx: 1600);
        expect(f.width, closeTo(paperMm * mm, 0.01));
        expect(f.height, closeTo(200 * mm, 0.01)); // 1600 dots / 8
        expect([f.marginLeft, f.marginTop, f.marginRight, f.marginBottom],
            everyElement(0));
      });
    }

    test('roll height is dynamic', () {
      double h(int px) => ReceiptPdfBuilder.pageFormat(ReceiptPaperWidth.mm80,
              widthPx: 576, heightPx: px)
          .height;
      expect(h(400), closeTo(50 * mm, 0.01));
      expect(h(4000), closeTo(500 * mm, 0.01));
    });

    test('A4: fixed portrait page with 10 mm margins', () {
      final f = ReceiptPdfBuilder.pageFormat(ReceiptPaperWidth.a4,
          widthPx: 2280, heightPx: 100);
      expect(f.width, closeTo(PdfPageFormat.a4.width, 0.01));
      expect(f.height, closeTo(PdfPageFormat.a4.height, 0.01));
      expect(f.marginLeft, closeTo(10 * mm, 0.01));
      expect(f.availableWidth, closeTo(190 * mm, 0.01));
    });
  });

  group('ReceiptPdfBuilder.build', () {
    test('80 mm roll → single page whose MediaBox is 80 mm, not A4', () async {
      final pdf = await ReceiptPdfBuilder.build(
        pngBytes: img.encodePng(raster(576, 800)),
        widthPx: 576,
        heightPx: 800,
        paper: ReceiptPaperWidth.mm80,
      );
      expect(pdf.pageCount, 1);
      final text = String.fromCharCodes(pdf.bytes);
      expect(text, contains('/MediaBox[0 0 226.77165 283.46457]')); // 80×100mm
      expect(text, isNot(contains('/MediaBox[0 0 595.27')));
    });

    test('A4 short invoice → one A4 page', () async {
      final pdf = await ReceiptPdfBuilder.build(
        pngBytes: img.encodePng(raster(2280, 1200)),
        widthPx: 2280,
        heightPx: 1200,
        paper: ReceiptPaperWidth.a4,
      );
      expect(pdf.pageCount, 1);
      expect(String.fromCharCodes(pdf.bytes),
          contains('/MediaBox[0 0 595.27559 841.88976]'));
    });

    test('A4 long invoice continues on further A4 pages', () async {
      // 277 mm printable at 12 px/mm (2280 px / 190 mm) = 3324 rows per page.
      final pdf = await ReceiptPdfBuilder.build(
        pngBytes: img.encodePng(raster(2280, 8000)),
        widthPx: 2280,
        heightPx: 8000,
        paper: ReceiptPaperWidth.a4,
      );
      expect(pdf.pageCount, 3);
      expect(pdf.format.height, closeTo(PdfPageFormat.a4.height, 0.01));
    });

    test('page breaks fall on blank rows, never through a text line', () {
      final im = raster(100, 1000); // ink rows y%40 < 24
      final cuts = ReceiptPdfBuilder.slices(im, 1000, 300);
      expect(cuts.first.$1, 0);
      expect(cuts.last.$2, 1000);
      for (final (s, e) in cuts) {
        expect(e - s, lessThanOrEqualTo(300));
        if (e != 1000) expect(e % 40, greaterThanOrEqualTo(24), reason: '$e');
      }
    });

    test('OS-selected A4 sheet for an 80 mm layout: true size, not scaled',
        () async {
      final png = img.encodePng(raster(576, 800));
      final pdf = await ReceiptPdfBuilder.build(
        pngBytes: png,
        widthPx: 576,
        heightPx: 800,
        paper: ReceiptPaperWidth.mm80,
        target: PdfPageFormat.a4,
      );
      expect(pdf.format.width, closeTo(PdfPageFormat.a4.width, 0.01));
      expect(pdf.pageCount, 1);
      // The receipt is placed at its true 72 mm width, not stretched to A4.
      expect(pdf.contentWidth, closeTo(72 * mm, 0.01));
    });

    test('configured or degenerate OS formats keep the configured page',
        () async {
      final png = img.encodePng(raster(576, 800));
      final configured = ReceiptPdfBuilder.pageFormat(ReceiptPaperWidth.mm80,
          widthPx: 576, heightPx: 800);
      for (final target in [
        configured,
        const PdfPageFormat(0.07, double.infinity), // Android "unknown" media
      ]) {
        final pdf = await ReceiptPdfBuilder.build(
          pngBytes: png,
          widthPx: 576,
          heightPx: 800,
          paper: ReceiptPaperWidth.mm80,
          target: target,
        );
        expect(pdf.format, configured);
      }
    });
  });
}
