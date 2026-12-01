import 'package:easy_localization/easy_localization.dart' hide TextDirection;

import '../../../../document_printing/document_printing_imports.dart'
    show DocumentFilterEntry, DocumentReportFilters;
import '../../item_profit_import.dart';

class ItemProfitBillLine {
  const ItemProfitBillLine({
    required this.number,
    required this.date,
    required this.customer,
    required this.kind,
    required this.value,
    required this.items,
  });

  final String number;
  final String date;
  final String customer;
  final String kind;
  final String value;
  final List<ItemProfitItemLine> items;
}

class ItemProfitItemLine {
  const ItemProfitItemLine({
    required this.name,
    required this.quantity,
    required this.price,
    required this.costPrice,
    required this.discount,
    required this.total,
    required this.profit,
    required this.notes,
  });

  final String name;
  final String quantity;
  final String price;
  final String costPrice;
  final String discount;
  final String total;
  final String profit;
  final String notes;
}

class ItemProfitDocumentData {
  const ItemProfitDocumentData({
    required this.filters,
    required this.summary,
    required this.bills,
  });

  final DocumentReportFilters filters;
  final List<DocumentFilterEntry> summary;
  final List<ItemProfitBillLine> bills;

  bool get isEmpty => bills.isEmpty;

  static String _f(double v) => formatNumber(v, decimals: 3);

  static ItemProfitDocumentData from(
    ItemProfitResponseModel data, {
    required DocumentReportFilters filters,
    required bool isAr,
  }) {
    const e = DocumentReportFilters.entry;
    return ItemProfitDocumentData(
      filters: filters,
      summary: [
        e('total_value', _f(data.totalValue)),
        e('total_cost', _f(data.totalCost)),
        e('total_qty', _f(data.totalQty)),
        e('total_profit', _f(data.totalProfit)),
      ],
      bills: [
        for (final branch in data.branchGroups) ...branch.bills,
      ].map((b) => _bill(b, isAr)).toList(),
    );
  }

  static ItemProfitBillLine _bill(BillModel b, bool isAr) => ItemProfitBillLine(
    number: '${b.blNo}',
    date: b.dateDisplay,
    customer: b.customerName.isNotEmpty
        ? b.customerName
        : 'without_customer'.tr(),
    kind: (b.isReturn ? 'return' : 'sale').tr(),
    value: _f(b.billValue),
    items: b.items.map((i) => _item(i, isAr)).toList(),
  );

  static ItemProfitItemLine _item(ItemProfitItemModel i, bool isAr) =>
      ItemProfitItemLine(
        name: isAr || i.matEName.trim().isEmpty ? i.matName : i.matEName,
        quantity: '${i.qty.toStringAsFixed(3)} ${i.unit}',
        price: i.price.toStringAsFixed(3),
        costPrice: _f(i.costPrice),
        discount: _f(i.discount),
        total: _f(i.total),
        profit: _f(i.profit),
        notes: i.notes,
      );
}
