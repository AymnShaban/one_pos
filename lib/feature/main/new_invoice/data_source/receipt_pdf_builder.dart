part of '../new_invoice_imports.dart';

/// A receipt PDF plus the page format it was laid out on. [format] is what
/// must be handed to the print engine (`Printing.layoutPdf(format:)`) —
/// otherwise the plugin asks the OS for its A4 default.
/// [contentWidth] is the printed width of the receipt image (points).
typedef ReceiptPdf = ({
  Uint8List bytes,
  PdfPageFormat format,
  int pageCount,
  double contentWidth,
});

/// Builds the PDF for a captured receipt raster. The ONLY place that turns
/// the saved designer paper ([ReceiptPaperWidth]) into page dimensions.
///
/// The raster (the exact image the designer preview / thermal printers use)
/// is always placed at its true printed width ([ReceiptPaperWidth.
/// contentWidthMm]) — never stretched to the page — so Arabic shaping, fonts,
/// QR codes and spacing are identical on every destination.
class ReceiptPdfBuilder {
  const ReceiptPdfBuilder._();

  static const double _mm = PdfPageFormat.mm;

  /// The configured page for [paper]:
  /// * roll  → paper width × content height, no margins (one continuous page);
  /// * sheet → fixed page (A4 portrait) with the paper's margins.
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

  /// Builds the document for [paper]. When the OS print dialog lays the job
  /// out on a different sheet ([target], e.g. the printer only offers A4 or a
  /// fixed-length roll), the receipt is placed on that sheet at its true size
  /// (continuing on further pages) instead of being scaled by the OS.
  static Future<ReceiptPdf> build({
    required Uint8List pngBytes,
    required int widthPx,
    required int heightPx,
    required ReceiptPaperWidth paper,
    PdfPageFormat? target,
  }) async {
    final configured =
        pageFormat(paper, widthPx: widthPx, heightPx: heightPx);
    final format = _resolve(configured, paper, target);

    final contentW =
        math.min(paper.contentWidthMm * _mm, format.availableWidth);
    final ptPerPx = contentW / widthPx;
    final fullH = heightPx * ptPerPx;

    // Page slices in raster rows. A roll page holds everything; otherwise cut
    // at blank rows so lines of text / QR codes are not split across pages.
    final rowsPerPage = (format.availableHeight / ptPerPx).floor();
    final pages = heightPx <= rowsPerPage + 1
        ? [(0, heightPx)]
        : slices(img.decodePng(pngBytes), heightPx, rowsPerPage);

    final doc = pw.Document();
    final image = pw.MemoryImage(pngBytes); // embedded once, shared by pages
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

  /// [target] wins only when it is a real, different sheet; a missing,
  /// degenerate (e.g. Android's "unknown" media) or equivalent format keeps
  /// the configured one.
  static PdfPageFormat _resolve(
    PdfPageFormat configured,
    ReceiptPaperWidth paper,
    PdfPageFormat? target,
  ) {
    if (target == null) return configured;
    bool near(double a, double b) => (a - b).abs() <= _mm;
    final degenerate = target.width < 20 * _mm ||
        target.height < 20 * _mm ||
        target.height > 10000 * _mm;
    if (degenerate ||
        (near(target.width, configured.width) &&
            near(target.height, configured.height))) {
      return configured;
    }
    final m = paper.marginMm * _mm;
    return target.copyWith(
      marginLeft: math.max(target.marginLeft, m),
      marginRight: math.max(target.marginRight, m),
      marginTop: math.max(target.marginTop, m),
      marginBottom: math.max(target.marginBottom, m),
    );
  }

  /// Row ranges of at most [rowsPerPage], each ending on a blank row when one
  /// exists in the last quarter of the page.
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
