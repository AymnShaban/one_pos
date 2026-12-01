import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:pdf/pdf.dart';

const mm = PdfPageFormat.mm;

img.Image raster(int w, int h, {int lineEvery = 40, int lineH = 24}) {
  final im = img.Image(width: w, height: h, numChannels: 3);
  img.fill(im, color: img.ColorRgb8(255, 255, 255));
  for (var y = 0; y < h; y += lineEvery) {
    img.fillRect(
      im,
      x1: 0,
      y1: y,
      x2: w - 1,
      y2: y + lineH - 1,
      color: img.ColorRgb8(0, 0, 0),
    );
  }
  return im;
}

void main() {
  group('Paper geometry table (single source of truth)', () {
    test('every paper is laid out at 8 dots/mm and fits its page', () {
      for (final p in ReceiptPaperWidth.values) {
        expect(p.contentWidthMm, p.dots / 8);
        expect(
          p.contentWidthMm + 2 * p.marginMm,
          lessThanOrEqualTo(p.paperWidthMm),
        );
      }
      expect(ReceiptPaperWidth.mm58.contentWidthMm, 48);
      expect(ReceiptPaperWidth.mm72.contentWidthMm, 64);
      expect(ReceiptPaperWidth.mm80.contentWidthMm, 72);
      expect(ReceiptPaperWidth.a4.contentWidthMm, 190);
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
        final f = ReceiptPdfBuilder.pageFormat(
          paper,
          widthPx: paper.dots,
          heightPx: 1600,
        );
        expect(f.width, closeTo(paperMm * mm, 0.01));
        expect(f.height, closeTo(200 * mm, 0.01));
        expect([
          f.marginLeft,
          f.marginTop,
          f.marginRight,
          f.marginBottom,
        ], everyElement(0));
      });
    }

    test('roll height is dynamic', () {
      double h(int px) => ReceiptPdfBuilder.pageFormat(
        ReceiptPaperWidth.mm80,
        widthPx: 576,
        heightPx: px,
      ).height;
      expect(h(400), closeTo(50 * mm, 0.01));
      expect(h(4000), closeTo(500 * mm, 0.01));
    });

    test('A4: fixed portrait page with 10 mm margins', () {
      final f = ReceiptPdfBuilder.pageFormat(
        ReceiptPaperWidth.a4,
        widthPx: 2280,
        heightPx: 100,
      );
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
      expect(text, contains('/MediaBox[0 0 226.77165 283.46457]'));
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
      expect(
        String.fromCharCodes(pdf.bytes),
        contains('/MediaBox[0 0 595.27559 841.88976]'),
      );
    });

    test('A4 long invoice continues on further A4 pages', () async {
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
      final im = raster(100, 1000);
      final cuts = ReceiptPdfBuilder.slices(im, 1000, 300);
      expect(cuts.first.$1, 0);
      expect(cuts.last.$2, 1000);
      for (final (s, e) in cuts) {
        expect(e - s, lessThanOrEqualTo(300));
        if (e != 1000) expect(e % 40, greaterThanOrEqualTo(24), reason: '$e');
      }
    });

    for (final (label, paper, heightPx) in [
      ('small 58 mm receipt', ReceiptPaperWidth.mm58, 300),
      ('80 mm receipt', ReceiptPaperWidth.mm80, 800),
      ('long 80 mm receipt (2 m of content)', ReceiptPaperWidth.mm80, 16000),
      ('72 mm receipt', ReceiptPaperWidth.mm72, 1200),
    ]) {
      test('$label: one page exactly paper width x content length', () async {
        final png = img.encodePng(raster(paper.dots, heightPx));
        final pdf = await ReceiptPdfBuilder.buildSync(
          pngBytes: png,
          widthPx: paper.dots,
          heightPx: heightPx,
          paper: paper,
        );
        expect(pdf.pageCount, 1, reason: 'no pagination for a roll');
        expect(pdf.format.width, closeTo(paper.paperWidthMm * mm, 0.01));
        expect(pdf.format.height, closeTo(heightPx / 8 * mm, 0.01));
        expect(pdf.format.marginTop + pdf.format.marginBottom, 0);
        expect(
          pdf.contentWidth,
          closeTo(paper.contentWidthMm * mm, 0.01),
          reason: 'printed at true size, not stretched',
        );
        expect(pdf.format.height, isNot(closeTo(PdfPageFormat.a4.height, 1)));
      });
    }

    test('changing the paper in the designer changes the PDF page', () async {
      final widths = <double>{};
      for (final paper in [
        ReceiptPaperWidth.mm58,
        ReceiptPaperWidth.mm72,
        ReceiptPaperWidth.mm80,
      ]) {
        final pdf = await ReceiptPdfBuilder.buildSync(
          pngBytes: img.encodePng(raster(paper.dots, 400)),
          widthPx: paper.dots,
          heightPx: 400,
          paper: paper,
        );
        widths.add(pdf.format.width);
      }
      expect(widths, hasLength(3));
    });

    test('system print (the OS dialog pre-selects A4): the PDF handed '
        'over is still the 80 mm invoice, not an A4 page', () async {
      const paper = ReceiptPaperWidth.mm80;
      final captured = ReceiptRaster(
        png: img.encodePng(raster(paper.dots, 1600)),
        widthPx: paper.dots,
        heightPx: 1600,
      );
      final boxes = _mediaBoxesMm(await systemPrintBytes(captured, paper));
      expect(boxes, hasLength(1));
      expect(boxes.single.w, closeTo(80, 0.01));
      expect(boxes.single.h, closeTo(1600 / 8, 0.01));
    });

    test(
      'A4 chosen in the designer: A4 pages, long content continues',
      () async {
        const paper = ReceiptPaperWidth.a4;
        final pdf = await ReceiptPdfBuilder.buildSync(
          pngBytes: img.encodePng(raster(paper.dots, 6000)),
          widthPx: paper.dots,
          heightPx: 6000,
          paper: paper,
        );
        expect(pdf.format.width, closeTo(PdfPageFormat.a4.width, 0.01));
        expect(pdf.format.height, closeTo(PdfPageFormat.a4.height, 0.01));
        expect(pdf.pageCount, greaterThan(1), reason: 'nothing is clipped');
      },
    );
  });
}

List<({double w, double h})> _mediaBoxesMm(List<int> pdf) {
  final re = RegExp(r'/MediaBox\s*\[\s*0\s+0\s+([\d.]+)\s+([\d.]+)\s*\]');
  return [
    for (final m in re.allMatches(String.fromCharCodes(pdf)))
      (w: double.parse(m.group(1)!) / mm, h: double.parse(m.group(2)!) / mm),
  ];
}
