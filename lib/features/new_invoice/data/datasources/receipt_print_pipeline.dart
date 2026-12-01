part of '../../new_invoice_imports.dart';

class ReceiptPrintJob {
  final ReceiptTemplate template;
  final CompanyReceiptConfig company;
  final ReceiptRenderData data;

  final ReceiptPaperWidth paper;

  final ReceiptDocument document;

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

class ReceiptPrintPipeline {
  ReceiptPrintPipeline(this._store);

  final ReceiptTemplateStore _store;

  ({ReceiptTemplate template, CompanyReceiptConfig company, String? error})
  loadLayout() {
    final r = _store.loadForPrint();
    ReceiptLayoutLog.trace('print', r.template);
    return (
      template: r.template,
      company: _store.loadCompany(),
      error: r.error,
    );
  }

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
