part of '../new_invoice_imports.dart';

/// Everything one print needs, resolved from the SAVED layout.
class ReceiptPrintJob {
  final ReceiptTemplate template;
  final CompanyReceiptConfig company;
  final ReceiptRenderData data;

  /// The saved designer paper — the only paper configuration used to print.
  final ReceiptPaperWidth paper;

  /// The logical receipt actually rasterized (same builder as the preview).
  final ReceiptDocument document;

  /// Set when the saved layout could not be read and the default was used;
  /// the UI surfaces it instead of printing the default silently.
  final String? layoutError;

  const ReceiptPrintJob({
    required this.template,
    required this.company,
    required this.data,
    required this.paper,
    required this.document,
    this.layoutError,
  });
}

/// Resolves WHAT to print (step 1–3 of [InvoicePrintEngine]): the saved
/// designer layout + its paper, mapped onto the real invoice.
///
///   saved layout + paper (store, read fresh) ─┐
///   real invoice → ReceiptRenderMapper ───────┴► ReceiptDocument.build ─► TemplateReceiptView
///                                                    (same as preview)      → raster → ESC/POS / PDF
///
/// The paper is ALWAYS the saved template's [ReceiptTemplate.paperWidth];
/// there is no per-print override, so preview, print and reprint agree.
/// Nothing is cached: [loadLayout] reads the store on every call, so a Save in
/// the designer is used by the very next print (or reprint) without
/// restarting the app.
class ReceiptPrintPipeline {
  ReceiptPrintPipeline(this._store);

  final ReceiptTemplateStore _store;

  /// The saved layout + company config, read fresh.
  ({ReceiptTemplate template, CompanyReceiptConfig company, String? error})
  loadLayout() {
    final r = _store.loadForPrint();
    ReceiptLayoutLog.trace('print', r.template);
    return (template: r.template, company: _store.loadCompany(), error: r.error);
  }

  /// Builds the job for [invoice] from the saved layout.
  ReceiptPrintJob prepare(InvoiceDetailsModel invoice, {required bool isAr}) {
    final layout = loadLayout();
    return build(
      invoice,
      template: layout.template,
      company: layout.company,
      isAr: isAr,
      layoutError: layout.error,
    );
  }

  /// Pure part of [prepare] (no storage access) — used by the sheet on
  /// rebuilds after the layout was loaded once for this print.
  static ReceiptPrintJob build(
    InvoiceDetailsModel invoice, {
    required ReceiptTemplate template,
    required CompanyReceiptConfig company,
    required bool isAr,
    String? layoutError,
  }) {
    final paper = template.paperWidth;
    final data = ReceiptRenderMapper.map(invoice, company: company, isAr: isAr);
    return ReceiptPrintJob(
      template: template,
      company: company,
      data: data,
      paper: paper,
      document: ReceiptDocument.build(
        template,
        data,
        widthDots: paper.dots,
        isAr: isAr,
      ),
      layoutError: layoutError,
    );
  }
}
