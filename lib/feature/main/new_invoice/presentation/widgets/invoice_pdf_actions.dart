part of '../../new_invoice_imports.dart';

/// Share / Save invoice PDF — the UI side (loading, success, cancel, error)
/// shared by every entry point (invoice details Share button, print sheet,
/// print preview). The document itself always comes from
/// [InvoicePrintEngine]: saved designer layout + paper → designer renderer →
/// [ReceiptPdfBuilder], i.e. the very same PDF that is printed.
class InvoicePdfActions {
  const InvoicePdfActions._();

  /// Builds the invoice PDF from the CURRENT saved design, showing a
  /// non-dismissible loading dialog meanwhile. Null (after an error message)
  /// when rendering failed.
  static Future<ReceiptPdf?> build(
    BuildContext context,
    InvoiceDetailsModel invoice,
  ) async {
    final isAr = context.locale.languageCode == 'ar';
    final navigator = Navigator.of(context, rootNavigator: true);
    context.showLoadingDialog(message: 'printing.generating_pdf'.tr());
    ReceiptPdf? pdf;
    try {
      final job = InvoicePrintEngine(getIt<ReceiptTemplateStore>())
          .prepare(invoice, isAr: isAr);
      final raster = await InvoicePrintEngine.render(context, job, isAr: isAr);
      if (raster != null) pdf = await InvoicePrintEngine.pdf(raster, job.paper);
    } catch (_) {
      pdf = null;
    } finally {
      navigator.pop(); // the loading dialog
    }
    if (pdf == null && context.mounted) {
      showCustomSnackBar(context, 'printing.render_failed'.tr(),
          type: AppSnackBarType.error);
    }
    return pdf;
  }

  /// Opens the native share sheet with the invoice PDF. [origin] (the tapped
  /// button's global rect) anchors the iPad popover.
  static Future<void> share(
    BuildContext context,
    InvoiceDetailsModel invoice, {
    Rect? origin,
  }) async {
    final pdf = await build(context, invoice);
    if (pdf == null || !context.mounted) return;
    await shareBuilt(context, pdf,
        name: InvoicePrintEngine.documentName(invoice), origin: origin);
  }

  /// Saves the invoice PDF on the device (native save UI).
  static Future<void> save(
    BuildContext context,
    InvoiceDetailsModel invoice,
  ) async {
    final pdf = await build(context, invoice);
    if (pdf == null || !context.mounted) return;
    await saveBuilt(context, pdf, name: InvoicePrintEngine.documentName(invoice));
  }

  /// Shares an already-built [pdf] (e.g. the one shown in the preview).
  static Future<void> shareBuilt(
    BuildContext context,
    ReceiptPdf pdf, {
    required String name,
    Rect? origin,
  }) async {
    try {
      await InvoicePrintEngine.share(pdf, name: name, origin: origin);
    } catch (_) {
      if (context.mounted) {
        showCustomSnackBar(context, 'printing.share_failed'.tr(),
            type: AppSnackBarType.error);
      }
    }
  }

  /// Saves an already-built [pdf]; reports saved / cancelled / failed.
  static Future<void> saveBuilt(
    BuildContext context,
    ReceiptPdf pdf, {
    required String name,
  }) async {
    try {
      final saved = await InvoicePrintEngine.save(pdf, name: name);
      if (!context.mounted) return;
      showCustomSnackBar(
        context,
        saved ? 'printing.pdf_saved'.tr() : 'printing.save_cancelled'.tr(),
        type: saved ? AppSnackBarType.success : AppSnackBarType.info,
      );
    } catch (_) {
      if (context.mounted) {
        showCustomSnackBar(context, 'printing.save_failed'.tr(),
            type: AppSnackBarType.error);
      }
    }
  }

  /// Global rect of the widget owning [context] — the share-popover anchor.
  static Rect? originOf(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}
