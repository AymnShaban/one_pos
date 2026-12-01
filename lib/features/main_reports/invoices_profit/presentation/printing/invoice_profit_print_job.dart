import '../../../../document_printing/document_printing_imports.dart';
import '../../invoice_profit_imports.dart';
import 'invoice_profit_document.dart';
import 'invoice_profit_document_data.dart';

class InvoiceProfitPrintJob {
  const InvoiceProfitPrintJob._();

  static DocumentPrintJob build(
    DocumentContext doc, {
    required InvoiceProfitResponseModel report,
    required DocumentReportFilters filters,
  }) {
    final data = InvoiceProfitDocumentData.from(
      report,
      filters: filters,
      isAr: doc.isAr,
    );
    return DocumentPrintJob(
      type: PrintableDocumentType.invoiceProfitReport,
      context: doc,
      reference: '${filters.period}:${report.hashCode}',
      isEmpty: data.isEmpty,
      builder: (c) => InvoiceProfitDocument(doc: c, data: data),
    );
  }
}
