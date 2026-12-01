part of 'item_model.dart';

bool _hasLimitedOffer(ItemModel m) =>
    m.priceAfterDiscount > 0 &&
    m.priceAfterDiscount < m.price &&
    (m.customerQuantity ?? 0) > 0;

double _flatUnitPrice(ItemModel m) =>
    m.priceAfterDiscount > 0 ? m.priceAfterDiscount : m.price;

double _offerSubtotal(ItemModel m) {
  if (_hasLimitedOffer(m)) {
    final discountLimit = m.customerQuantity ?? 0;
    final discountQty = m.salesQuantity > discountLimit
        ? discountLimit
        : m.salesQuantity.toDouble();
    final normalQty = m.salesQuantity - discountQty;
    return (discountQty * m.priceAfterDiscount) + (normalQty * m.price);
  }
  return _flatUnitPrice(m) * m.salesQuantity;
}

List<CartItemModel> _toCartItems(ItemModel m, int startRowNumber) {
  CartItemModel row(num qty, double unitPrice, int rowNumber) => CartItemModel(
    productId: m.productId,
    productArName: m.productArName,
    productEnName: m.productEnName,
    defaultUnitName: m.defaultUnitArName ?? '',
    price: unitPrice,
    stockQuantity: m.stockQuantity,
    quantity: qty,
    discountPercent: m.effectiveLineDiscountPercent,
    rowNumber: rowNumber,
  );

  if (_hasLimitedOffer(m)) {
    final limit = m.customerQuantity ?? 0;
    if (m.salesQuantity > limit) {
      return [
        row(limit, m.priceAfterDiscount, startRowNumber),
        row(m.salesQuantity - limit, m.price, startRowNumber + 1),
      ];
    }
    return [row(m.salesQuantity, m.priceAfterDiscount, startRowNumber)];
  }
  return [row(m.salesQuantity, _flatUnitPrice(m), startRowNumber)];
}
