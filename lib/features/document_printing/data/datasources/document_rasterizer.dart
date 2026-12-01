part of '../../document_printing_imports.dart';

abstract interface class DocumentRasterizer {
  Future<ReceiptRaster?> rasterize(DocumentPrintJob job);
}

class OverlayDocumentRasterizer implements DocumentRasterizer {
  OverlayDocumentRasterizer(this._context);

  final BuildContext _context;

  @override
  Future<ReceiptRaster?> rasterize(DocumentPrintJob job) async {
    if (!_context.mounted) return null;
    final overlay = Overlay.maybeOf(_context, rootOverlay: true);
    if (overlay == null) return null;
    final logo = job.context.logo;
    if (logo != null) {
      await precacheImage(logo, _context, onError: (_, __) {});
    }
    final key = GlobalKey();
    final entry = OverlayEntry(
      builder: (_) => DocumentCaptureSurface(boundaryKey: key, job: job),
    );
    overlay.insert(entry);
    try {
      return await InvoicePrintEngine.rasterize(key, job.paper);
    } finally {
      entry
        ..remove()
        ..dispose();
    }
  }
}

class DocumentCaptureSurface extends StatelessWidget {
  const DocumentCaptureSurface({
    super.key,
    required this.boundaryKey,
    required this.job,
  });

  final GlobalKey boundaryKey;

  final DocumentPrintJob job;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      top: 0,
      child: Transform.translate(
        offset: const Offset(-100000, 0),
        child: ReceiptCaptureBoundary(key: boundaryKey, child: job.build()),
      ),
    );
  }
}
