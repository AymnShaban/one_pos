import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/feature/main/new_invoice/new_invoice_imports.dart';

CartItemModel item(int id, {double price = 10, num qty = 2, num disc = 0}) =>
    CartItemModel(
      productId: id,
      productArName: 'p$id',
      productEnName: 'p$id',
      defaultUnitName: 'unit',
      price: price,
      stockQuantity: 100,
      quantity: qty,
      discountPercent: disc,
    );

PayReceiptModel receipt(double value) => PayReceiptModel(
      payingValue: value,
      payingType: 1,
      payWayName: 'cash',
      payWayEnName: 'cash',
    );

void main() {
  late CartBloc bloc;
  setUp(() => bloc = CartBloc());
  tearDown(() => bloc.close());

  group('invoice calculations', () {
    test('normal: subtotal = Σ qty×price', () {
      bloc.add(AddItemToCart(item(1, price: 10, qty: 2)));
      bloc.add(AddItemToCart(item(2, price: 5, qty: 3)));
      return expectLater(
        bloc.stream,
        emitsThrough(predicate<CartState>(
            (s) => s.subtotal == 35 && s.totalAfterAdjustments == 35)),
      );
    });

    test('recalculates after a quantity change', () async {
      bloc.add(AddItemToCart(item(1, price: 10, qty: 2)));
      bloc.add(const UpdateItemQuantity(productId: 1, quantity: 5));
      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CartState>((s) => s.subtotal == 50)),
      );
    });

    test('recalculates after removing a product', () async {
      bloc.add(AddItemToCart(item(1, price: 10, qty: 2)));
      bloc.add(const RemoveItemFromCart(1));
      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CartState>((s) => s.subtotal == 0)),
      );
    });

    test('applies a percentage invoice discount', () async {
      bloc.add(AddItemToCart(item(1, price: 10, qty: 2))); // subtotal 20
      bloc.add(const UpdateDiscountPercent(10));
      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CartState>((s) =>
            s.discountAmount == 2 && s.totalAfterAdjustments == 18)),
      );
    });

    test('negative invoice discount is clamped to 0', () async {
      bloc.add(AddItemToCart(item(1, price: 10, qty: 2)));
      bloc.add(const UpdateDiscountPercent(-25));
      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CartState>((s) =>
            s.discountPercent == 0 &&
            s.discountAmount == 0 &&
            s.totalAfterAdjustments == 20)),
      );
    });

    test('discount above 100% cannot make the total negative', () async {
      bloc.add(AddItemToCart(item(1, price: 10, qty: 2))); // subtotal 20
      bloc.add(const UpdateDiscountPercent(150));
      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CartState>((s) =>
            s.discountPercent == 100 &&
            s.discountAmount == 20 &&
            s.totalAfterAdjustments == 0)),
      );
    });

    test('negative unit price is clamped to 0', () async {
      bloc.add(AddItemToCart(item(1, price: 10, qty: 2)));
      bloc.add(const UpdateItemPrice(index: 0, newPrice: -5));
      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CartState>((s) => s.subtotal == 0)),
      );
    });

    test('negative quantity is clamped to 0', () async {
      bloc.add(AddItemToCart(item(1, price: 10, qty: 2)));
      bloc.add(const UpdateItemQuantity(productId: 1, quantity: -3));
      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CartState>((s) => s.subtotal == 0)),
      );
    });

    test('line discount above 100% yields a zero line, never negative',
        () async {
      bloc.add(AddItemToCart(item(1, price: 10, qty: 2)));
      bloc.add(const UpdateItemDiscount(index: 0, discount: 200));
      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CartState>(
            (s) => s.items.first.discountPercent == 100 && s.subtotal == 0)),
      );
    });

    test('empty cart totals are zero', () {
      expect(bloc.state.subtotal, 0);
      expect(bloc.state.totalAfterAdjustments, 0);
    });

    test('clearing the cart resets all totals', () async {
      bloc.add(AddItemToCart(item(1, price: 10, qty: 2)));
      bloc.add(const UpdateDiscountPercent(10));
      bloc.add(const ClearCart());
      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CartState>((s) =>
            s.items.isEmpty &&
            s.subtotal == 0 &&
            s.discountAmount == 0 &&
            s.totalAfterAdjustments == 0)),
      );
    });
  });

  group('payments', () {
    test('sums multiple valid payments and computes remaining', () async {
      bloc.add(AddItemToCart(item(1, price: 10, qty: 2))); // total 20
      bloc.add(AddPayReceipt(receipt(5)));
      bloc.add(AddPayReceipt(receipt(3)));
      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CartState>(
            (s) => s.totalPaid == 8 && s.remaining == 12)),
      );
    });

    test('rejects a negative payment', () async {
      bloc.add(AddItemToCart(item(1, price: 10, qty: 2)));
      bloc.add(AddPayReceipt(receipt(-5)));
      bloc.add(AddPayReceipt(receipt(4)));
      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CartState>(
            (s) => s.receipts.length == 1 && s.totalPaid == 4)),
      );
    });

    test('overpayment produces a negative remaining (credit/change)', () async {
      bloc.add(AddItemToCart(item(1, price: 10, qty: 2))); // total 20
      bloc.add(AddPayReceipt(receipt(25)));
      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CartState>((s) => s.remaining == -5)),
      );
    });
  });
}
