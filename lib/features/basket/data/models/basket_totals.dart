part of '../../basket_imports.dart';

class BasketTotals {
  final double subtotal;
  final double adjustmentAmount;
  final double netAmount;
  final num totalQuantity;
  final int itemCount;
  final double totalPaid;

  const BasketTotals._({
    required this.subtotal,
    required this.adjustmentAmount,
    required this.netAmount,
    required this.totalQuantity,
    required this.itemCount,
    required this.totalPaid,
  });

  double get remaining => netAmount - totalPaid;

  factory BasketTotals.compute({
    required List<ItemModel> items,
    required double adjustmentPercent,
    required bool isAddition,
    required List<Map<String, dynamic>> payments,
  }) {
    final subtotal = BasketCheckout.subtotal(items);
    final percent = BasketCheckout.allowedAdjustmentPercent(
      percent: adjustmentPercent,
      isAddition: isAddition,
      policy: BasketPricingPolicy.current(),
    );
    final adjustment = isAddition
        ? FinancialRules.additionAmount(subtotal, percent)
        : FinancialRules.percentAmount(subtotal, percent);
    return BasketTotals._(
      subtotal: subtotal,
      adjustmentAmount: adjustment,
      netAmount: isAddition ? subtotal + adjustment : subtotal - adjustment,
      totalQuantity: items.fold<num>(0, (sum, i) => sum + i.salesQuantity),
      itemCount: items.length,
      totalPaid: payments.fold<double>(
        0,
        (sum, p) => sum + (p['amount'] as double),
      ),
    );
  }
}
