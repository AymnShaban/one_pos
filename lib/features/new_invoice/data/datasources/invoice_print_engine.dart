part of '../../new_invoice_imports.dart';

class InvoicePrintEngine {
  InvoicePrintEngine(ReceiptTemplateStore store)
    : _pipeline = ReceiptPrintPipeline(store);

  final ReceiptPrintPipeline _pipeline;

  ({ReceiptTemplate template, CompanyReceiptConfig company, String? error})
  loadLayout() => _pipeline.loadLayout();

  ReceiptPrintJob prepare(InvoiceDetailsModel invoice, {required bool isAr}) =>
      _pipeline.prepare(invoice, isAr: isAr);

  static ReceiptPrintJob job(
    InvoiceDetailsModel invoice, {
    required ReceiptTemplate template,
    required CompanyReceiptConfig company,
    required bool isAr,
  }) => ReceiptPrintPipeline.build(
    invoice,
    template: template,
    company: company,
    isAr: isAr,
  );

  static String documentName(InvoiceDetailsModel invoice) =>
      'invoice_${invoice.invoiceNo}';

  static Future<ReceiptRaster?> render(
    BuildContext context,
    ReceiptPrintJob job, {
    required bool isAr,
  }) async {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return null;
    final logos = <ImageProvider>{
      for (final it in job.document.items)
        if (it.kind == ReceiptDocKind.logo)
          it.logoAsset.isNotEmpty
              ? AssetImage(it.logoAsset)
              : FileImage(File(it.logoPath)),
    };
    await Future.wait([
      for (final logo in logos)
        precacheImage(logo, context, onError: (_, __) {}),
    ]);

    final key = GlobalKey();
    final entry = OverlayEntry(
      builder: (_) =>
          ReceiptPrintSurface(boundaryKey: key, job: job, isAr: isAr),
    );
    overlay.insert(entry);
    try {
      return await rasterize(key, job.paper);
    } finally {
      entry
        ..remove()
        ..dispose();
    }
  }

  static Future<ReceiptRaster?> rasterize(
    GlobalKey surfaceKey,
    ReceiptPaperWidth paper,
  ) async {
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        surfaceKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    return captureBoundary(boundary, paper);
  }

  static const int maxCaptureBandPx = 4096;

  static Future<ReceiptRaster?> captureBoundary(
    RenderRepaintBoundary boundary,
    ReceiptPaperWidth paper, {
    int bandPx = maxCaptureBandPx,
  }) async {
    final ratio = paper.rasterScale;
    final widthPx = (boundary.size.width * ratio).ceil();
    final heightPx = (boundary.size.height * ratio).ceil();
    if (heightPx > bandPx && boundary is RenderReceiptCaptureBoundary) {
      return _captureInBands(boundary, ratio, widthPx, heightPx, bandPx);
    }
    final image = await boundary.toImage(pixelRatio: ratio);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return null;
      return ReceiptRaster(
        png: bytes.buffer.asUint8List(),
        widthPx: image.width,
        heightPx: image.height,
      );
    } finally {
      image.dispose();
    }
  }

  static Future<ReceiptRaster?> _captureInBands(
    RenderReceiptCaptureBoundary boundary,
    double ratio,
    int widthPx,
    int heightPx,
    int bandPx,
  ) async {
    final stitcher = await _BandStitcher.start(widthPx, heightPx);
    try {
      final logicalWidth = boundary.size.width;
      for (var top = 0; top < heightPx; top += bandPx) {
        final rows = math.min(bandPx, heightPx - top);
        final image = await boundary.toImageRegion(
          Rect.fromLTWH(0, top / ratio, logicalWidth, rows / ratio),
          pixelRatio: ratio,
        );
        try {
          final data = await image.toByteData(
            format: ui.ImageByteFormat.rawStraightRgba,
          );
          if (data == null) return null;
          stitcher.add(
            top: top,
            rows: math.min(rows, image.height),
            srcWidth: image.width,
            pixels: TransferableTypedData.fromList([data]),
          );
        } finally {
          image.dispose();
        }
      }
      final png = await stitcher.finish();
      return ReceiptRaster(png: png, widthPx: widthPx, heightPx: heightPx);
    } finally {
      stitcher.close();
    }
  }

  static Future<ReceiptPdf> pdf(
    ReceiptRaster raster,
    ReceiptPaperWidth paper,
  ) => ReceiptPdfBuilder.build(
    pngBytes: raster.png,
    widthPx: raster.widthPx,
    heightPx: raster.heightPx,
    paper: paper,
  );

  static Future<List<int>?> escPos(
    ReceiptRaster raster,
    ReceiptPrintJob job,
  ) async {
    final paper = ReceiptBuilder.escPosPaper(job.paper);
    if (paper == null) {
      throw ArgumentError.value(
        job.paper,
        'paper',
        'is not a thermal roll; print it via PDF',
      );
    }
    final profile = await ReceiptBuilder.profile();
    final png = raster.png;
    final threshold = thermalInkThreshold(job.template);
    return Isolate.run(() {
      final image = img.decodePng(png);
      if (image == null) return null;
      return ReceiptBuilder.encode(
        image,
        paper,
        profile,
        inkThreshold: threshold,
      );
    });
  }

  static int? thermalInkThreshold(ReceiptTemplate t) =>
      t.style == ReceiptStyle.modern ? ReceiptBuilder.greyInkThreshold : null;

  static Future<void> share(
    ReceiptPdf pdf, {
    required String name,
    Rect? origin,
  }) => Printing.sharePdf(
    bytes: pdf.bytes,
    filename: '$name.pdf',
    bounds: origin,
  );

  static Future<bool> save(ReceiptPdf pdf, {required String name}) async {
    final fileName = '$name.pdf';
    if (kIsWeb) {
      return Printing.sharePdf(bytes: pdf.bytes, filename: fileName);
    }
    final path = await saveFileImpl(fileName, pdf.bytes);
    if (path == null) return false;
    if (!Platform.isAndroid && !Platform.isIOS) {
      await File(path).writeAsBytes(pdf.bytes, flush: true);
    }
    return true;
  }

  @visibleForTesting
  static Future<String?> Function(String fileName, Uint8List bytes)
  saveFileImpl = (fileName, bytes) => FilePicker.platform.saveFile(
    fileName: fileName,
    type: FileType.custom,
    allowedExtensions: const ['pdf'],
    bytes: bytes,
  );

  static Future<bool> printToSystem(
    ReceiptRaster raster,
    ReceiptPaperWidth paper, {
    required String name,
  }) async {
    final format = ReceiptPdfBuilder.pageFormat(
      paper,
      widthPx: raster.widthPx,
      heightPx: raster.heightPx,
    );
    return Printing.layoutPdf(
      name: name,
      format: format,
      forceCustomPrintPaper: paper.isRoll,
      onLayout: (_) => systemPrintBytes(raster, paper),
    );
  }
}
