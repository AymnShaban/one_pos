part of '../../document_printing_imports.dart';

class DocumentPdfBuilder {
  const DocumentPdfBuilder._();

  static const double footerMm = 8;

  static Future<ReceiptPdf> pages(
    ReceiptRaster raster,
    ReceiptPaperWidth paper,
  ) {
    final png = raster.png;
    final w = raster.widthPx;
    final h = raster.heightPx;
    return Isolate.run(() => buildSync(png, w, h, paper));
  }

  static Future<ReceiptPdf> buildSync(
    Uint8List png,
    int widthPx,
    int heightPx,
    ReceiptPaperWidth paper, {
    img.Image? Function(Uint8List bytes)? decoder,
  }) async {
    const mm = PdfPageFormat.mm;
    final format = PdfPageFormat(
      paper.paperWidthMm * mm,
      (paper.pageHeightMm ?? 297) * mm,
      marginAll: paper.marginMm * mm,
    );
    final contentW = math.min(paper.contentWidthMm * mm, format.availableWidth);
    final ptPerPx = contentW / widthPx;
    final bodyH = format.availableHeight - footerMm * mm;
    final rowsPerPage = (bodyH / ptPerPx).floor();
    final decoded = (decoder ?? img.decodePng)(png);
    final ranges = heightPx <= rowsPerPage
        ? [(0, heightPx)]
        : slices(decoded, heightPx, rowsPerPage);
    final doc = pw.Document();
    final image = decoded == null
        ? pw.MemoryImage(png)
        : pw.ImageImage(decoded);
    final total = ranges.length;
    for (var i = 0; i < total; i++) {
      final (start, end) = ranges[i];
      doc.addPage(
        pw.Page(
          pageFormat: format,
          build: (_) => pw.Column(
            children: [
              pw.SizedBox(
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
                        height: heightPx * ptPerPx,
                        fit: pw.BoxFit.fill,
                      ),
                    ),
                  ],
                ),
              ),
              pw.Spacer(),
              pw.Text(
                pageLabel(i + 1, total),
                style: const pw.TextStyle(fontSize: 9),
              ),
            ],
          ),
        ),
      );
    }
    return (
      bytes: await doc.save(),
      format: format,
      pageCount: total,
      contentWidth: contentW,
    );
  }

  static String pageLabel(int page, int total) => '$page / $total';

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
          if (_blank(image, y)) {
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

  static bool _blank(img.Image image, int y) {
    if (y >= image.height) return false;
    for (var x = 0; x < image.width; x++) {
      final p = image.getPixel(x, y);
      final transparent = p.length > 3 && p.aNormalized < 0.5;
      if (!transparent && p.luminance < 245) return false;
    }
    return true;
  }
}
