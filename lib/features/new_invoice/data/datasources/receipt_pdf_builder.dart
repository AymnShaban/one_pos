part of '../../new_invoice_imports.dart';

typedef ReceiptPdf = ({
  Uint8List bytes,
  PdfPageFormat format,
  int pageCount,
  double contentWidth,
});

class ReceiptPdfBuilder {
  const ReceiptPdfBuilder._();

  static const double _mm = PdfPageFormat.mm;

  static PdfPageFormat pageFormat(
    ReceiptPaperWidth paper, {
    required int widthPx,
    required int heightPx,
  }) {
    final pageHeightMm = paper.pageHeightMm;
    if (pageHeightMm == null) {
      return PdfPageFormat(
        paper.paperWidthMm * _mm,
        heightPx * paper.contentWidthMm / widthPx * _mm,
        marginAll: 0,
      );
    }
    return PdfPageFormat(
      paper.paperWidthMm * _mm,
      pageHeightMm * _mm,
      marginAll: paper.marginMm * _mm,
    );
  }

  static Future<ReceiptPdf> build({
    required Uint8List pngBytes,
    required int widthPx,
    required int heightPx,
    required ReceiptPaperWidth paper,
  }) => Isolate.run(
    () => buildSync(
      pngBytes: pngBytes,
      widthPx: widthPx,
      heightPx: heightPx,
      paper: paper,
    ),
  );

  @visibleForTesting
  static Future<ReceiptPdf> buildSync({
    required Uint8List pngBytes,
    required int widthPx,
    required int heightPx,
    required ReceiptPaperWidth paper,
  }) async {
    final format = pageFormat(paper, widthPx: widthPx, heightPx: heightPx);

    final contentW = math.min(
      paper.contentWidthMm * _mm,
      format.availableWidth,
    );
    final ptPerPx = contentW / widthPx;
    final fullH = heightPx * ptPerPx;

    final rowsPerPage = (format.availableHeight / ptPerPx).floor();
    final pages = heightPx <= rowsPerPage + 1
        ? [(0, heightPx)]
        : slices(img.decodePng(pngBytes), heightPx, rowsPerPage);

    final doc = pw.Document();
    final image = pw.MemoryImage(pngBytes);
    for (final (start, end) in pages) {
      doc.addPage(
        pw.Page(
          pageFormat: format,
          build: (_) => pw.Align(
            alignment: pw.Alignment.topCenter,
            child: pw.SizedBox(
              width: contentW,
              height: (end - start) * ptPerPx,
              child: pw.Stack(
                overflow: pw.Overflow.clip,
                children: [
                  pw.Positioned(
                    left: 0,
                    top: -start * ptPerPx,
                    child: pw.Image(
                      image,
                      width: contentW,
                      height: fullH,
                      fit: pw.BoxFit.fill,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return (
      bytes: await doc.save(),
      format: format,
      pageCount: pages.length,
      contentWidth: contentW,
    );
  }

  @visibleForTesting
  static List<(int, int)> slices(
    img.Image? image,
    int heightPx,
    int rowsPerPage,
  ) {
    final out = <(int, int)>[];
    var start = 0;
    while (heightPx - start > rowsPerPage) {
      var cut = start + rowsPerPage;
      if (image != null) {
        final floor = start + (rowsPerPage * 3) ~/ 4;
        for (var y = cut; y > floor; y--) {
          if (_isBlankRow(image, y)) {
            cut = y;
            break;
          }
        }
      }
      out.add((start, cut));
      start = cut;
    }
    out.add((start, heightPx));
    return out;
  }

  static bool _isBlankRow(img.Image image, int y) {
    if (y >= image.height) return false;
    for (var x = 0; x < image.width; x++) {
      final p = image.getPixel(x, y);
      final transparent = p.length > 3 && p.aNormalized < 0.5;
      if (!transparent && p.luminance < 245) return false;
    }
    return true;
  }
}
