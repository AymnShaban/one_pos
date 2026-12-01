part of '../../../basket_imports.dart';

class BasketLineEditor {
  final ItemModel item;

  const BasketLineEditor(this.item);

  static bool get canSeePrices => appCanSeePrices;

  static BasketPricingPolicy get pricing => BasketPricingPolicy.current();

  double get currentDiscountPercent {
    final manual = item.lineDiscountPercent;
    if (manual != null) return manual;
    final price = item.price;
    final pad = item.priceAfterDiscount;
    return (price > 0 && pad > 0 && pad < price) ? (1 - pad / price) * 100 : 0;
  }

  bool get isSecondUnitPrice => item.priceAfterDiscount > item.price;

  double get effectivePrice =>
      isSecondUnitPrice ? item.priceAfterDiscount : item.price;

  static String format(num v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    var s = v.toStringAsFixed(2);
    if (s.contains('.')) {
      s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return s;
  }

  ItemModel? withQuantity(String value) {
    final q = NumericInput.parse(value);
    if (q == null || q <= 0) return null;
    return item.copyWith(salesQuantity: q);
  }

  ItemModel? withDiscount(String value) {
    if (!canSeePrices || !pricing.canApplyDiscounts) return null;
    final d = NumericInput.parse(value);
    if (d == null || d < 0 || d > 100) return null;
    return item.copyWith(
      priceAfterDiscount: item.price,
      lineDiscountPercent: d,
      clearLineDiscount: d <= 0,
    );
  }

  ItemModel? withPrice(String value) {
    if (!canSeePrices || !pricing.canEditPrices) return null;
    final p = NumericInput.parse(value);
    if (p == null || p <= 0) return null;
    if (item.lineDiscountPercent != null) {
      return item.copyWith(price: p, priceAfterDiscount: p);
    }
    if (isSecondUnitPrice && p > item.price) {
      return item.copyWith(priceAfterDiscount: p);
    }
    final d = currentDiscountPercent;
    final pad = d <= 0 ? p : p * (1 - d / 100);
    return item.copyWith(price: p, priceAfterDiscount: pad);
  }
}
