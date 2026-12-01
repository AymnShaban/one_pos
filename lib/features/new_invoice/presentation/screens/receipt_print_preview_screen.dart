part of '../../new_invoice_imports.dart';

class ReceiptPrintPreviewScreen extends StatefulWidget {
  const ReceiptPrintPreviewScreen({
    super.key,
    required this.pdf,
    required this.fileName,
    required this.onPrint,
  });

  final ReceiptPdf pdf;
  final String fileName;
  final Future<void> Function() onPrint;

  @override
  State<ReceiptPrintPreviewScreen> createState() =>
      _ReceiptPrintPreviewScreenState();
}

class _ReceiptPrintPreviewScreenState extends State<ReceiptPrintPreviewScreen> {
  bool _printing = false;

  static const EdgeInsets previewMessageMargin = EdgeInsets.fromLTRB(
    16,
    0,
    16,
    50 + 16,
  );

  ReceiptPdf get pdf => widget.pdf;
  String get fileName => widget.fileName;

  Future<void> _guardedPrint() async {
    if (_printing) return;
    setState(() => _printing = true);
    try {
      await widget.onPrint();
    } catch (_) {
      if (mounted) {
        AppSnackBar.show(
          context,
          'printing.print_failed'.tr(),
          type: AppSnackBarType.error,
          margin: previewMessageMargin,
        );
      }
    } finally {
      if (mounted) setState(() => _printing = false);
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
        allowPrinting: false,
        allowSharing: false,
        actions: [
          PdfPreviewAction(
            icon: _printing
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    Icons.print_outlined,
                    semanticLabel: 'printing.print'.tr(),
                  ),
            onPressed: (_, __, ___) => _guardedPrint(),
          ),
          PdfPreviewAction(
            icon: const Icon(Icons.share_outlined),
            onPressed: (c, __, ___) => InvoicePdfActions.shareBuilt(
              c,
              pdf,
              name: fileName,
              origin: InvoicePdfActions.originOf(c),
              messageMargin: previewMessageMargin,
            ),
          ),
          PdfPreviewAction(
            icon: const Icon(Icons.download_outlined),
            onPressed: (c, __, ___) => InvoicePdfActions.saveBuilt(
              c,
              pdf,
              name: fileName,
              messageMargin: previewMessageMargin,
            ),
          ),
        ],
      ),
    );
  }
}
