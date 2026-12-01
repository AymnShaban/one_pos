part of '../../document_printing_imports.dart';

class DocumentPreviewScreen extends StatelessWidget {
  const DocumentPreviewScreen({
    super.key,
    required this.pdf,
    required this.fileName,
  });

  final ReceiptPdf pdf;

  final String fileName;

  static Future<void> _run(
    BuildContext context,
    Future<void> Function(DocumentOutputPort port) op,
    String failureKey,
  ) async {
    try {
      await op(GetIt.instance<DocumentOutputPort>());
    } catch (_) {
      if (context.mounted) {
        showCustomSnackBar(
          context,
          failureKey.tr(),
          type: AppSnackBarType.error,
        );
      }
    }
  }

  Future<void> _print(BuildContext context) => _run(
    context,
    (_) => Printing.layoutPdf(
      name: fileName,
      format: pdf.format,
      onLayout: (_) async => pdf.bytes,
    ),
    DocumentPrintBloc.printFailedKey,
  );

  Future<void> _share(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null || !box.hasSize
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    return _run(
      context,
      (port) => port.share(pdf, name: fileName, origin: origin),
      DocumentPrintBloc.shareFailedKey,
    );
  }

  Future<void> _save(BuildContext context) => _run(context, (port) async {
    final saved = await port.save(pdf, name: fileName);
    if (saved && context.mounted) {
      showCustomSnackBar(
        context,
        'document_printing.pdf_saved'.tr(),
        type: AppSnackBarType.success,
      );
    }
  }, DocumentPrintBloc.saveFailedKey);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.mainAppColor,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          'printing.preview'.tr(),
          style: AppTextTheme.titleSmallBold.copyWith(color: Colors.white),
        ),
      ),
      body: PdfPreview(
        build: (_) async => pdf.bytes,
        initialPageFormat: pdf.format,
        pdfFileName: '$fileName.pdf',
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
        allowPrinting: false,
        allowSharing: false,
        actions: [
          PdfPreviewAction(
            icon: const Icon(Icons.print_outlined),
            onPressed: (c, __, ___) => _print(c),
          ),
          PdfPreviewAction(
            icon: const Icon(Icons.share_outlined),
            onPressed: (c, __, ___) => _share(c),
          ),
          PdfPreviewAction(
            icon: const Icon(Icons.download_outlined),
            onPressed: (c, __, ___) => _save(c),
          ),
        ],
      ),
    );
  }
}
