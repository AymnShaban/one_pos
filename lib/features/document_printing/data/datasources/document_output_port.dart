part of '../../document_printing_imports.dart';

abstract interface class DocumentOutputPort {
  Future<ReceiptPdf> pdf(ReceiptRaster raster, ReceiptPaperWidth paper);

  Future<List<int>?> escPos(ReceiptRaster raster, ReceiptPaperWidth paper);

  Future<String?> sendThermal(String mac, List<int> bytes);

  Future<bool> printToSystem(
    ReceiptRaster raster,
    ReceiptPaperWidth paper, {
    required String name,
  });

  Future<void> share(ReceiptPdf pdf, {required String name, ui.Rect? origin});

  Future<bool> save(ReceiptPdf pdf, {required String name});
}

class PrinterDocumentOutputPort implements DocumentOutputPort {
  PrinterDocumentOutputPort(this._printer);

  final PrinterDataSource _printer;

  @override
  Future<ReceiptPdf> pdf(ReceiptRaster raster, ReceiptPaperWidth paper) =>
      paper.isRoll
      ? InvoicePrintEngine.pdf(raster, paper)
      : DocumentPdfBuilder.pages(raster, paper);

  @override
  Future<List<int>?> escPos(
    ReceiptRaster raster,
    ReceiptPaperWidth paper,
  ) async {
    final escPaper = ReceiptBuilder.escPosPaper(paper);
    if (escPaper == null) return null;
    final profile = await ReceiptBuilder.profile();
    final png = raster.png;
    return Isolate.run(() {
      final image = img.decodePng(png);
      if (image == null) return null;
      return ReceiptBuilder.encode(image, escPaper, profile);
    });
  }

  @override
  Future<String?> sendThermal(String mac, List<int> bytes) async {
    final connected = await _printer.isConnected();
    final linkUp = connected.fold((_) => false, (v) => v);
    if (!linkUp || _printer.connectedMac != mac) {
      final conn = await _printer.connect(mac);
      final failed = conn.fold<Failure?>((f) => f, (_) => null);
      if (failed != null) return failed.message;
    }
    final written = await _printer.writeBytes(bytes);
    return written.fold<String?>((f) => f.message, (_) => null);
  }

  @override
  Future<bool> printToSystem(
    ReceiptRaster raster,
    ReceiptPaperWidth paper, {
    required String name,
  }) async {
    if (paper.isRoll) {
      return InvoicePrintEngine.printToSystem(raster, paper, name: name);
    }
    final pdf = await DocumentPdfBuilder.pages(raster, paper);
    return Printing.layoutPdf(
      name: name,
      format: pdf.format,
      onLayout: (_) async => pdf.bytes,
    );
  }

  @override
  Future<void> share(ReceiptPdf pdf, {required String name, ui.Rect? origin}) =>
      InvoicePrintEngine.share(pdf, name: name, origin: origin);

  @override
  Future<bool> save(ReceiptPdf pdf, {required String name}) =>
      InvoicePrintEngine.save(pdf, name: name);
}
