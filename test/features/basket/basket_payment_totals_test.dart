import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/core/utils/financial_rules.dart';
import 'package:one_pos/features/basket/basket_imports.dart';

ItemModel _line(double price, num qty) => const ItemModel.empty().copyWith(
  productId: 1,
  barCode: 'B1',
  price: price,
  priceAfterDiscount: price,
  salesQuantity: qty,
);

BasketTotals _totals(List<double> paid) => BasketTotals.compute(
  items: [_line(2.5, 4), _line(1.25, 2)],
  adjustmentPercent: 0,
  isAddition: false,
  payments: [
    for (final amount in paid) {'amount': amount},
  ],
);

CheckoutBlocker? _check(BasketTotals t, {bool hasCustomer = false}) =>
    BasketCheckout.validate(
      branchId: 1,
      finalValue: t.netAmount,
      totalPaid: t.totalPaid,
      hasCustomer: hasCustomer,
    );

void main() {
  tearDown(() async => GetIt.I.reset());

  test('POS-007: normal sale totals and remaining', () {
    final t = _totals(const []);
    expect(t.netAmount, 12.5);
    expect(t.remaining, 12.5);
    expect(_check(t), CheckoutBlocker.unpaidWithoutCustomer);
  });

  test('POS-007: exact payment leaves nothing remaining and can be sent', () {
    final t = _totals(const [10, 2.5]);
    expect(t.totalPaid, 12.5);
    expect(t.remaining, 0);
    expect(_check(t), isNull);
  });

  test('POS-007: partial payment needs a customer (credit sale)', () {
    final t = _totals(const [5]);
    expect(t.remaining, 7.5);
    expect(_check(t), CheckoutBlocker.unpaidWithoutCustomer);
    expect(_check(t, hasCustomer: true), isNull);
  });

  test('POS-007: overpayment is reported as a negative remaining amount', () {
    final t = _totals(const [20]);
    expect(t.remaining, -7.5);
    expect(_check(t), isNull);
    expect(FinancialRules.paymentAmount('', remaining: t.remaining), isNull);
  });

  test('POS-007: fractional amounts stay within the fully-paid tolerance', () {
    final t = _totals(const [0.1, 0.2, 12.2]);
    expect(FinancialRules.isFullyPaid(t.netAmount, t.totalPaid), isTrue);
  });
}
