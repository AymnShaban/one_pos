import '../../../../core/utils/quantity.dart';
import 'invoice_product.dart';

class AddStockItemsRequest {
  final String storeCode;
  final List<AddStockItem> items;

  const AddStockItemsRequest({required this.storeCode, required this.items});

  static AddStockItemsRequest? fromCounts({
    required String storeCode,
    required List<({String mtid, num qty, String barcode})> counts,
  }) {
    if (counts.any((c) => !Quantity.isWhole(c.qty))) return null;
    return AddStockItemsRequest(
      storeCode: storeCode,
      items: [
        for (final c in counts)
          AddStockItem(
            mtid: c.mtid,
            qty: Quantity.round(c.qty).toInt(),
            barcode: c.barcode,
          ),
      ],
    );
  }

  static AddStockItemsRequest? fromProducts({
    required String storeCode,
    required List<InvoiceProduct> products,
  }) {
    return fromCounts(
      storeCode: storeCode,
      counts: products
          .map(
            (p) => (
              mtid: p.productId.toString(),
              qty: p.realQuantity,
              barcode: p.barcode,
            ),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'storeCode': storeCode,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}

class AddStockItem {
  final String mtid;
  final int qty;
  final String barcode;

  const AddStockItem({
    required this.mtid,
    required this.qty,
    required this.barcode,
  });

  Map<String, dynamic> toJson() {
    return {'mtid': mtid, 'qty': qty, 'barcode': barcode};
  }
}
