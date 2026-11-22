part of '../../new_invoice_imports.dart';

/// Print preview: shows the EXACT PDF the engine sends to the printer (same
/// bytes, same page format), so what is previewed is what prints.
class ReceiptPrintPreviewScreen extends StatelessWidget {
  const ReceiptPrintPreviewScreen({
    super.key,
    required this.pdf,
    required this.fileName,
    required this.onPrint,
  });

  final ReceiptPdf pdf;
  final String fileName;
  final Future<void> Function() onPrint;

  /// PRN-011: one OS print dialog at a time, and a failure is reported.
  static bool _printing = false;

  Future<void> _guardedPrint(BuildContext context) async {
    if (_printing) return;
    _printing = true;
    try {
      await onPrint();
    } catch (_) {
      if (context.mounted) {
        showCustomSnackBar(context, 'printing.print_failed'.tr());
      }
    } finally {
      _printing = false;
    }
  }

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
        // Print / share / save all go through the engine with THIS document,
        // instead of PdfPreview's built-in actions.
        allowPrinting: false,
        allowSharing: false,
        actions: [
          PdfPreviewAction(
            icon: const Icon(Icons.print_outlined),
            onPressed: (c, __, ___) => _guardedPrint(c),
          ),
          PdfPreviewAction(
            icon: const Icon(Icons.share_outlined),
            onPressed: (c, __, ___) => InvoicePdfActions.shareBuilt(c, pdf,
                name: fileName, origin: InvoicePdfActions.originOf(c)),
          ),
          PdfPreviewAction(
            icon: const Icon(Icons.download_outlined),
            onPressed: (c, __, ___) =>
                InvoicePdfActions.saveBuilt(c, pdf, name: fileName),
          ),
        ],
      ),
    );
  }
}
