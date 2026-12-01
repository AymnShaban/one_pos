part of '../../basket_imports.dart';

enum CheckoutBlocker { noBranch, negativeTotal, unpaidWithoutCustomer }

class BasketPricingPolicy {
  final bool canEditPrices;
  final bool canApplyDiscounts;

  const BasketPricingPolicy({
    required this.canEditPrices,
    required this.canApplyDiscounts,
  });

  factory BasketPricingPolicy.current() {
    final service = appPermissionsOrNull;
    return BasketPricingPolicy(
      canEditPrices: service?.canEditPrices ?? false,
      canApplyDiscounts: service?.canApplyDiscounts ?? false,
    );
  }

  static bool changesPrice(ItemModel before, ItemModel after) =>
      before.price != after.price ||
      (before.priceAfterDiscount != after.priceAfterDiscount &&
          after.lineDiscountPercent == before.lineDiscountPercent);

  static bool changesDiscount(ItemModel before, ItemModel after) =>
      (before.lineDiscountPercent ?? 0) != (after.lineDiscountPercent ?? 0);

  bool allowsEdit(ItemModel before, ItemModel after) {
    if (changesDiscount(before, after) && !canApplyDiscounts) return false;
    if (changesPrice(before, after) && !canEditPrices) return false;
    return true;
  }
}

class BasketCheckout {
  const BasketCheckout._();

  static double allowedAdjustmentPercent({
    required double percent,
    required bool isAddition,
    required BasketPricingPolicy policy,
  }) {
    if (isAddition || policy.canApplyDiscounts) return percent;
    return 0;
  }

  static double subtotal(List<ItemModel> basket) =>
      basket.fold<double>(0, (sum, item) => sum + item.totalSplitPrice);

  static List<CartItemModel> buildItems(List<ItemModel> basket) {
    final rows = <CartItemModel>[];
    for (final item in basket) {
      rows.addAll(item.toCartItems(startRowNumber: rows.length + 1));
    }
    return rows;
  }

  static double rowsTotal(List<CartItemModel> rows) => rows.fold<double>(
    0,
    (sum, r) =>
        sum +
        FinancialRules.lineNet(
          quantity: r.quantity,
          price: r.price,
          discountPercent: r.discountPercent,
        ),
  );

  static CheckoutBlocker? validate({
    required int? branchId,
    required double finalValue,
    required double totalPaid,
    required bool hasCustomer,
  }) {
    if (branchId == null || branchId <= 0) return CheckoutBlocker.noBranch;
    if (finalValue < 0) return CheckoutBlocker.negativeTotal;
    if (!hasCustomer && !FinancialRules.isFullyPaid(finalValue, totalPaid)) {
      return CheckoutBlocker.unpaidWithoutCustomer;
    }
    return null;
  }
}
