part of '../basket_imports.dart';

/// Why a checkout cannot be submitted yet.
enum CheckoutBlocker {
  /// No valid branch is selected (POS-015 — never fall back to branch 1).
  noBranch,

  /// The computed invoice total is negative.
  negativeTotal,

  /// The invoice is not fully paid and no customer account is selected, so
  /// nobody would owe the remaining balance (POS-007).
  unpaidWithoutCustomer,
}

/// Pure checkout math and validation for the live basket flow
/// (Sales tab → Hive basket → BasketPosSummary → NewInvoiceBloc).
///
/// Kept free of widgets so the exact payload rows and rules used by the
/// PAYMENT button are unit-tested.
class BasketCheckout {
  const BasketCheckout._();

  /// Sum of the basket line totals (offer rules + manual line discount).
  static double subtotal(List<ItemModel> basket) =>
      basket.fold<double>(0, (sum, item) => sum + item.totalSplitPrice);

  /// Invoice rows sent to the server, numbered 1..n across all lines. Lines
  /// with a quantity-limited offer expand to two rows so that the sum of the
  /// rows equals [subtotal] (POS-001).
  static List<CartItemModel> buildItems(List<ItemModel> basket) {
    final rows = <CartItemModel>[];
    for (final item in basket) {
      rows.addAll(item.toCartItems(startRowNumber: rows.length + 1));
    }
    return rows;
  }

  /// Sum of `quantity * price * (1 - discountPercent / 100)` over [rows] —
  /// what the server computes from the line items.
  static double rowsTotal(List<CartItemModel> rows) => rows.fold<double>(
        0,
        (sum, r) => sum +
            FinancialRules.lineNet(
              quantity: r.quantity,
              price: r.price,
              discountPercent: r.discountPercent,
            ),
      );

  /// Returns the first rule that blocks submission, or null when the invoice
  /// may be sent.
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
