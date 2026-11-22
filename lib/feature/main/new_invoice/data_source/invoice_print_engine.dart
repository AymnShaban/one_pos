part of '../new_invoice_imports.dart';

/// The captured receipt image — exactly what the shared renderer
/// ([TemplateReceiptView], also used by the designer preview) drew.
class ReceiptRaster {
  const ReceiptRaster({
    required this.png,
    required this.widthPx,
    required this.heightPx,
  });

  final Uint8List png;
  final int widthPx;
  final int heightPx;
}

/// THE invoice printing engine. Every invoice print, reprint, preview, share
/// and save goes through it, so all destinations use the one configuration
/// saved in the Invoice Designer:
///
///   1. load the saved layout + paper      ([loadLayout], read fresh each time)
///   2. resolve the paper geometry          ([ReceiptPaperWidth] — single table)
///   3. generate the invoice content        ([job] → [ReceiptDocument])
///   4. render it with the designer's renderer ([render] → [ReceiptPrintSurface])
///   5. build the output document           ([pdf] — the ONLY PDF builder; [escPos])
///   6. deliver it                          ([printToSystem], [share], [save];
///                                           Bluetooth/built-in bytes go to the
///                                           existing PrinterBloc)
///   7. preview                             ([ReceiptPrintPreviewScreen], same PDF)
class InvoicePrintEngine {
  InvoicePrintEngine(ReceiptTemplateStore store)
      : _pipeline = ReceiptPrintPipeline(store);

  final ReceiptPrintPipeline _pipeline;

  /// Step 1: the saved layout + company config (never cached).
  ({ReceiptTemplate template, CompanyReceiptConfig company, String? error})
      loadLayout() => _pipeline.loadLayout();

  /// Steps 1–3 in one call: the job for [invoice] from the current saved
  /// layout. Reprints call this again, so they follow the latest saved design.
  ReceiptPrintJob prepare(InvoiceDetailsModel invoice, {required bool isAr}) =>
      _pipeline.prepare(invoice, isAr: isAr);

  /// Steps 2–3 for an already-loaded layout.
  static ReceiptPrintJob job(
    InvoiceDetailsModel invoice, {
    required ReceiptTemplate template,
    required CompanyReceiptConfig company,
    required bool isAr,
  }) =>
      ReceiptPrintPipeline.build(
        invoice,
        template: template,
        company: company,
        isAr: isAr,
      );

  /// File name (without extension) used for every delivery of [invoice].
  static String documentName(InvoiceDetailsModel invoice) =>
      'invoice_${invoice.invoiceNo}';

  /// Step 4 from anywhere: lays [job] out off-screen in the root [Overlay]
  /// with the designer's renderer ([ReceiptPrintSurface]) and captures it.
  /// The logo (an async file image) is decoded first so it is never missing
  /// from the capture. Null when there is no overlay or the capture failed.
  static Future<ReceiptRaster?> render(
    BuildContext context,
    ReceiptPrintJob job, {
    required bool isAr,
  }) async {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return null;
    final logos = {
      for (final it in job.document.items)
        if (it.kind == ReceiptDocKind.logo && it.logoPath.isNotEmpty) it.logoPath,
    };
    await Future.wait([
      for (final path in logos)
        precacheImage(FileImage(File(path)), context, onError: (_, __) {}),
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
      // PRN-010: remove AND dispose the off-screen entry.
      entry
        ..remove()
        ..dispose();
    }
  }

  /// Captures the [ReceiptPrintSurface] identified by [surfaceKey]
  /// at the paper's raster scale (1:1 with the head for thermal rolls).
  static Future<ReceiptRaster?> rasterize(
    GlobalKey surfaceKey,
    ReceiptPaperWidth paper,
  ) async {
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        surfaceKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: paper.rasterScale);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return null;
      return ReceiptRaster(
        png: bytes.buffer.asUint8List(),
        widthPx: image.width,
        heightPx: image.height,
      );
    } finally {
      // PRN-010: release the native image memory right away.
      image.dispose();
    }
  }

  /// Step 5a: the PDF on the configured paper (or on the OS-selected
  /// [target] sheet, at true size — see [ReceiptPdfBuilder.build]).
  static Future<ReceiptPdf> pdf(
    ReceiptRaster raster,
    ReceiptPaperWidth paper, {
    PdfPageFormat? target,
  }) =>
      ReceiptPdfBuilder.build(
        pngBytes: raster.png,
        widthPx: raster.widthPx,
        heightPx: raster.heightPx,
        paper: paper,
        target: target,
      );

  /// Step 5b: ESC/POS bytes for a thermal roll. Null when the raster cannot
  /// be decoded. Throws [ArgumentError] for sheet paper (check
  /// [ReceiptPaperWidth.isThermal] first).
  static Future<List<int>?> escPos(
    ReceiptRaster raster,
    ReceiptPrintJob job,
  ) async {
    final image = img.decodePng(raster.png);
    if (image == null) return null;
    return ReceiptBuilder.build(
      image,
      job.paper,
      inkThreshold: thermalInkThreshold(job.template),
    );
  }

  /// The Default Invoice (modern style) uses grey labels/dividers that the
  /// ESC/POS 127 threshold would drop, so its raster is binarized first.
  /// Classic templates keep their original raster unchanged.
  static int? thermalInkThreshold(ReceiptTemplate t) =>
      t.style == ReceiptStyle.modern ? ReceiptBuilder.greyInkThreshold : null;

  /// Step 6: opens the native share sheet with [pdf] as `<name>.pdf`.
  ///
  /// Android: the printing plugin writes it to `cache/share/` and shares a
  /// FileProvider `content://` URI (`application/pdf`, read permission
  /// granted to the receiver). iOS: written to the temp dir and shared via
  /// `UIActivityViewController`; [origin] anchors the iPad popover. Neither
  /// platform reports whether the user picked a target or cancelled, so
  /// cancelling is simply a no-op.
  static Future<void> share(
    ReceiptPdf pdf, {
    required String name,
    Rect? origin,
  }) =>
      Printing.sharePdf(bytes: pdf.bytes, filename: '$name.pdf', bounds: origin);

  /// Step 6: saves [pdf] on the device through the platform's own save UI.
  /// Returns false when the user cancelled.
  ///
  /// * Android: system "Create document" picker (Storage Access Framework) —
  ///   the user picks the folder (e.g. Downloads); no storage permission
  ///   needed, the file is written to the chosen location.
  /// * iOS: Files export sheet ("Save to Files").
  /// * Desktop: save dialog, then the bytes are written to the chosen path.
  /// * Web: browser download.
  static Future<bool> save(ReceiptPdf pdf, {required String name}) async {
    final fileName = '$name.pdf';
    if (kIsWeb) {
      return Printing.sharePdf(bytes: pdf.bytes, filename: fileName);
    }
    final path = await saveFileImpl(fileName, pdf.bytes);
    if (path == null) return false;
    if (!Platform.isAndroid && !Platform.isIOS) {
      // file_picker only returns a path on desktop; it does not write.
      await File(path).writeAsBytes(pdf.bytes, flush: true);
    }
    return true;
  }

  /// Native save UI (seam for tests). Returns the chosen path, or null when
  /// cancelled.
  @visibleForTesting
  static Future<String?> Function(String fileName, Uint8List bytes)
      saveFileImpl = (fileName, bytes) => FilePicker.platform.saveFile(
            fileName: fileName,
            type: FileType.custom,
            allowedExtensions: const ['pdf'],
            bytes: bytes,
          );

  /// Step 6 (OS print dialog / AirPrint / desktop / web). Requests the
  /// configured paper; if the user's printer lays the job out on another
  /// sheet, the receipt is re-laid on it at true size rather than scaled.
  static Future<bool> printToSystem(
    ReceiptRaster raster,
    ReceiptPaperWidth paper, {
    required String name,
  }) async {
    final doc = await pdf(raster, paper);
    return Printing.layoutPdf(
      name: name,
      format: doc.format,
      // iOS: use this exact roll size instead of the closest standard paper.
      forceCustomPrintPaper: paper.isRoll,
      onLayout: (selected) async =>
          (await pdf(raster, paper, target: selected)).bytes,
    );
  }
}
