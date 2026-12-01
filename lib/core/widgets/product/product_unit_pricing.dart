import '../../models/item_model.dart';

class ProductUnitPricing {
  const ProductUnitPricing(this.product, this.unit);

  final ItemModel product;
  final ProductUnit? unit;

  double get price {
    final u = unit;
    if (u != null) {
      return u.retail > 0 ? u.retail : (u.sale > 0 ? u.sale : product.price);
    }
    return product.price;
  }

  double get priceAfterDiscount {
    final u = unit;
    if (u != null) {
      return u.effectivePrice > 0
          ? u.effectivePrice
          : product.priceAfterDiscount;
    }
    return product.priceAfterDiscount;
  }

  bool get hasDiscount => priceAfterDiscount > 0 && priceAfterDiscount != price;

  ItemModel get basketItem {
    final u = unit;
    if (u == null) return product;
    final bc = (u.barcode != null && u.barcode!.isNotEmpty)
        ? u.barcode!
        : product.barCode;
    return product.copyWith(
      price: price,
      priceAfterDiscount: priceAfterDiscount,
      unitArName: u.unitArName,
      unitEnName: u.unitEnName,
      unitValue: u.unitValue,
      barCode: bc,
    );
  }
}
