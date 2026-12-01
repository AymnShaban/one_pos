import '../../../../document_printing/document_printing_imports.dart';
import '../../../shared/printing/report_print_helpers.dart';
import '../../item_profit_import.dart';
import 'item_profit_document.dart';
import 'item_profit_document_data.dart';

class ItemProfitPrintJob {
  const ItemProfitPrintJob._();

  static DocumentPrintJob build(
    DocumentContext doc, {
    required ItemProfitResponseModel report,
    required DocumentReportFilters filters,
  }) {
    final data = ItemProfitDocumentData.from(
      report,
      filters: filters,
      isAr: doc.isAr,
    );
    return DocumentPrintJob(
      type: PrintableDocumentType.itemProfitReport,
      context: doc,
      reference: '${filters.period}:${report.hashCode}',
      isEmpty: data.isEmpty,
      builder: (c) => ItemProfitDocument(doc: c, data: data),
    );
  }

  static DocumentReportFilters capture(
    BuildContext context, {
    required DateTime fromDate,
    required DateTime toDate,
    required PriceTypeModel salePrice,
    required PriceTypeModel costPrice,
    required Map<String, bool> flags,
  }) => DocumentReportFilters(
    fromDate: fromDate,
    toDate: toDate,
    entries: DocumentFilterEntry.compact([
      ReportPrintHelpers.branches(
        context.read<BranchesBloc>().state,
        context.isArabic,
      ),
      DocumentReportFilters.entry('sale_price', salePrice.label),
      DocumentReportFilters.entry('cost_price', costPrice.label),
      ...flags.entries.map((f) => DocumentReportFilters.flag(f.key, f.value)),
    ]),
  );
}
