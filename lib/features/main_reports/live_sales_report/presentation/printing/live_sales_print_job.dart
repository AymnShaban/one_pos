part of '../../live_sales_report_imports.dart';

class LiveSalesPrintJob {
  const LiveSalesPrintJob._();

  static DocumentPrintJob build(
    DocumentContext doc, {
    required List<SalesMovementsReportPage> items,
    required DocumentReportFilters filters,
    List<String> sellerHeaders = const [],
  }) {
    final data = LiveSalesDocumentData.from(
      items,
      filters: filters,
      sellerHeaders: sellerHeaders,
    );
    return DocumentPrintJob(
      type: PrintableDocumentType.liveSalesReport,
      context: doc,
      reference: '${filters.period}:${Object.hashAll(items)}',
      isEmpty: data.isEmpty,
      builder: (c) => LiveSalesDocument(doc: c, data: data),
    );
  }

  static DocumentFilterEntry? _names(String key, List<String> names) =>
      names.isEmpty ? null : DocumentReportFilters.entry(key, names.join(', '));

  static DocumentReportFilters filters({
    required DateTime fromDate,
    required DateTime toDate,
    required List<String> branches,
    required List<String> sellers,
    required bool branchCurrency,
    required bool weight,
  }) => DocumentReportFilters(
    fromDate: fromDate,
    toDate: toDate,
    entries: DocumentFilterEntry.compact([
      _names('live_sales_report.branches', branches),
      _names('live_sales_report.sellers', sellers),
      DocumentReportFilters.flag(
        'live_sales_report.show_in_branch_currency',
        branchCurrency,
      ),
      DocumentReportFilters.flag('live_sales_report.show_weight', weight),
    ]),
  );
}
