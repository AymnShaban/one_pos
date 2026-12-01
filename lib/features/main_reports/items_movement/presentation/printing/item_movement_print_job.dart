import 'package:easy_localization/easy_localization.dart' hide TextDirection;

import '../../../../document_printing/document_printing_imports.dart';
import '../../../shared/printing/inventory_print_filters.dart';
import '../../items_movement_import.dart';
import 'item_movement_document.dart';

class ItemMovementPrintJob {
  const ItemMovementPrintJob._();

  static const _fmt = ReportFormatters.threeDecimals;

  static ItemMovementDocumentData data(
    ItemMovementResponseModel report,
    DocumentReportFilters filters,
  ) {
    final totals = ItemMovementTotals.fromItems(report.items);
    const e = DocumentReportFilters.entry;
    return ItemMovementDocumentData(
      filters: filters,
      summary: [
        e('total_items', '${report.items.length}'),
        e('total_in', _fmt(totals.totalIn)),
        e('total_out', _fmt(totals.totalOut)),
        e('net_movement', _fmt(totals.net)),
      ],
      items: report.items.map(_item).toList(),
    );
  }

  static ItemMovementItemLine _item(ItemMovementItemModel item) {
    const e = DocumentReportFilters.entry;
    return ItemMovementItemLine(
      name: item.materialName,
      code: item.materialId,
      stats: [
        e('total_in', _fmt(item.totalInQty ?? 0)),
        e('total_out', _fmt(item.totalOutQty ?? 0)),
        e('balance', _fmt(item.finalBalance ?? 0)),
        e('max_purchase', _fmt(item.maxPurchase)),
        e('min_purchase', _fmt(item.minPurchase)),
        e('avg_purchase', _fmt(item.avgPurchase)),
        e('max_sell', _fmt(item.maxSell)),
        e('min_sell', _fmt(item.minSell)),
        e('avg_sell', _fmt(item.avgSell)),
      ],
      rows: item.rows.map((r) {
        final inQty = r.qty1 ?? 0;
        final outQty = r.qty2 ?? 0;
        final doc = [
          '${r.billName}${r.number == null ? '' : ' #${r.number}'}',
          ReportFormatters.dateString(r.date),
          if (r.isPosted) 'posted'.tr(),
        ].join('\n');
        return [
          doc,
          r.store,
          r.customer,
          _fmt(inQty),
          _fmt(outQty),
          _fmt(inQty - outQty),
        ];
      }).toList(),
    );
  }

  static DocumentPrintJob build(
    DocumentContext doc, {
    required ItemMovementResponseModel report,
    required DocumentReportFilters filters,
  }) {
    final d = data(report, filters);
    return DocumentPrintJob(
      type: PrintableDocumentType.itemsMovementReport,
      context: doc,
      reference: '${filters.period}:${report.hashCode}',
      isEmpty: d.isEmpty,
      builder: (c) => ItemMovementDocument(doc: c, data: d),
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
    CurrencyModel? currency,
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
        currency: currency,
        sources: sources,
      ),
      ...InventoryPrintFilters.options(options),
    ]),
  );
}
