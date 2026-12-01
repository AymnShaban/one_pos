import '../../../../document_printing/document_printing_imports.dart';
import '../../../shared/printing/inventory_print_filters.dart';
import '../../item_movement_balance_import.dart';
import 'item_balance_document.dart';

class ItemBalancePrintJob {
  const ItemBalancePrintJob._();

  static const _fmt = ReportFormatters.twoDecimalsOrZero;

  static ItemBalanceDocumentData data(
    ItemMovementBalanceResponseModel report,
    DocumentReportFilters filters, {
    required bool isAr,
  }) {
    final totals = ItemMovementBalanceTotals.fromRows(report.rows);
    const e = DocumentReportFilters.entry;
    return ItemBalanceDocumentData(
      filters: filters,
      summary: [
        e('items', '${totals.itemsCount}'),
        e('opening_balance', _fmt(totals.opening)),
        e('incoming', _fmt(totals.incoming)),
        e('outgoing', _fmt(totals.outgoing)),
        e('closing_balance', _fmt(totals.closing)),
      ],
      lines: report.rows.map((r) => _line(r, isAr)).toList(),
    );
  }

  static ItemBalanceLine _line(ItemMovementBalanceItemModel r, bool isAr) {
    if (r.isGroupHeader) {
      return ItemBalanceLine(name: r.groupName ?? '', isGroup: true);
    }
    return ItemBalanceLine(
      name: isAr || r.mtEName.trim().isEmpty ? r.mtName : r.mtEName,
      barcode: r.barcode,
      quantities: [r.bRasid, r.matEnt, r.matOut, r.afRasid].map(_fmt).toList(),
      costs: [r.bCost, r.entCost, r.outCost, r.matCost].map(_fmt).toList(),
      totals: [r.bTotal, r.entTotal, r.outTotal, r.matTotal].map(_fmt).toList(),
    );
  }

  static DocumentPrintJob build(
    DocumentContext doc, {
    required ItemMovementBalanceResponseModel report,
    required DocumentReportFilters filters,
  }) {
    final d = data(report, filters, isAr: doc.isAr);
    return DocumentPrintJob(
      type: PrintableDocumentType.itemBalanceReport,
      context: doc,
      reference: '${filters.period}:${report.hashCode}',
      isEmpty: d.isEmpty,
      builder: (c) => ItemBalanceDocument(doc: c, data: d),
    );
  }

  static DocumentReportFilters capture({
    required bool isAr,
    required DateTime fromDate,
    required DateTime toDate,
    ProductModel? product,
    GroupModel? group,
    StoreModel? store,
    CostCenterModel? costCenter,
    List<String> sources = const [],
    Map<String, bool> options = const {},
  }) => DocumentReportFilters(
    fromDate: fromDate,
    toDate: toDate,
    entries: DocumentFilterEntry.compact([
      ...InventoryPrintFilters.entries(
        isAr: isAr,
        product: product,
        group: group,
        store: store,
        costCenter: costCenter,
        sources: sources,
      ),
      ...InventoryPrintFilters.options(options),
    ]),
  );
}
