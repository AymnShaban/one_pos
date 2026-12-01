part of '../../new_invoice_imports.dart';

class InvoicePdfActions {
  const InvoicePdfActions._();

  static Future<ReceiptPdf?> build(
    BuildContext context,
    InvoiceDetailsModel invoice,
  ) async {
    final isAr = context.isArabic;
    final navigator = Navigator.of(context, rootNavigator: true);
    context.showLoadingDialog(message: 'printing.generating_pdf'.tr());
    ReceiptPdf? pdf;
    try {
      final job = InvoicePrintEngine(
        getIt<ReceiptTemplateStore>(),
      ).prepare(invoice, isAr: isAr);
      final raster = await InvoicePrintEngine.render(context, job, isAr: isAr);
      if (raster != null) pdf = await InvoicePrintEngine.pdf(raster, job.paper);
    } catch (_) {
      pdf = null;
    } finally {
      navigator.pop();
    }
    if (pdf == null && context.mounted) {
      showCustomSnackBar(
        context,
        'printing.render_failed'.tr(),
        type: AppSnackBarType.error,
      );
    }
    return pdf;
  }

  static Future<void> share(
    BuildContext context,
    InvoiceDetailsModel invoice, {
    Rect? origin,
  }) async {
    final pdf = await build(context, invoice);
    if (pdf == null || !context.mounted) return;
    await shareBuilt(
      context,
      pdf,
      name: InvoicePrintEngine.documentName(invoice),
      origin: origin,
    );
  }

  static Future<void> save(
    BuildContext context,
    InvoiceDetailsModel invoice,
  ) async {
    final pdf = await build(context, invoice);
    if (pdf == null || !context.mounted) return;
    await saveBuilt(
      context,
      pdf,
      name: InvoicePrintEngine.documentName(invoice),
    );
  }

  static Future<void> shareBuilt(
    BuildContext context,
    ReceiptPdf pdf, {
    required String name,
    Rect? origin,
    EdgeInsetsGeometry? messageMargin,
  }) async {
    try {
      await InvoicePrintEngine.share(pdf, name: name, origin: origin);
    } catch (_) {
      if (context.mounted) {
        AppSnackBar.show(
          context,
          'printing.share_failed'.tr(),
          type: AppSnackBarType.error,
          margin: messageMargin,
        );
      }
    }
  }

  static Future<void> saveBuilt(
    BuildContext context,
    ReceiptPdf pdf, {
    required String name,
    EdgeInsetsGeometry? messageMargin,
  }) async {
    try {
      final saved = await InvoicePrintEngine.save(pdf, name: name);
      if (!context.mounted) return;
      AppSnackBar.show(
        context,
        saved ? 'printing.pdf_saved'.tr() : 'printing.save_cancelled'.tr(),
        type: saved ? AppSnackBarType.success : AppSnackBarType.info,
        margin: messageMargin,
      );
    } catch (_) {
      if (context.mounted) {
        AppSnackBar.show(
          context,
          'printing.save_failed'.tr(),
          type: AppSnackBarType.error,
          margin: messageMargin,
        );
      }
    }
  }

  static Rect? originOf(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}
