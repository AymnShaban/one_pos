import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/core/permissions/permissions.dart';
import 'package:one_pos/features/auth/data/models/user_model.dart';
import 'package:one_pos/features/basket/basket_imports.dart';

UserModel _user({bool full = false, bool showPrice = true}) => UserModel(
  userId: 1,
  userName: 'u',
  fullUserName: 'User',
  token: 't',
  fullAccess: full,
  showPrice: showPrice,
);

ItemModel _line({double price = 10, double? discount}) =>
    const ItemModel.empty().copyWith(
      productId: 5,
      barCode: 'B5',
      price: price,
      priceAfterDiscount: price,
      salesQuantity: 2,
      lineDiscountPercent: discount,
    );

void main() {
  group('PermissionService pricing rules', () {
    test('cashier who sees prices may NOT edit prices or grant discounts', () {
      final svc = PermissionService(userReader: () => _user());
      expect(svc.canSeePrices, isTrue);
      expect(svc.can(AppFeature.prices), PermissionDecision.allowed);
      expect(svc.canEditPrices, isFalse);
      expect(svc.canApplyDiscounts, isFalse);
      expect(svc.can(AppFeature.discount), PermissionDecision.unknownContract);
    });

    test('full-access user may edit prices and grant discounts', () {
      final svc = PermissionService(userReader: () => _user(full: true));
      expect(svc.canEditPrices, isTrue);
      expect(svc.canApplyDiscounts, isTrue);
    });

    test('guest may do nothing', () {
      final svc = PermissionService(userReader: () => null);
      expect(svc.canEditPrices, isFalse);
      expect(svc.canApplyDiscounts, isFalse);
    });
  });

  group('BasketPricingPolicy', () {
    const cashier = BasketPricingPolicy(
      canEditPrices: false,
      canApplyDiscounts: false,
    );
    const manager = BasketPricingPolicy(
      canEditPrices: true,
      canApplyDiscounts: true,
    );

    test('quantity change is always allowed', () {
      final before = _line();
      expect(
        cashier.allowsEdit(before, before.copyWith(salesQuantity: 5)),
        isTrue,
      );
    });

    test('price change requires the price permission', () {
      final before = _line();
      final after = before.copyWith(price: 0.01, priceAfterDiscount: 0.01);
      expect(cashier.allowsEdit(before, after), isFalse);
      expect(manager.allowsEdit(before, after), isTrue);
    });

    test('second-unit/offer price change requires the price permission', () {
      final before = _line();
      expect(
        cashier.allowsEdit(before, before.copyWith(priceAfterDiscount: 1)),
        isFalse,
      );
    });

    test(
      'adding, changing or removing a line discount requires permission',
      () {
        final plain = _line();
        final discounted = _line(discount: 30);
        expect(
          cashier.allowsEdit(plain, plain.copyWith(lineDiscountPercent: 100)),
          isFalse,
        );
        expect(
          cashier.allowsEdit(
            discounted,
            discounted.copyWith(lineDiscountPercent: 50),
          ),
          isFalse,
        );
        expect(cashier.allowsEdit(discounted, plain), isFalse);
        expect(
          manager.allowsEdit(plain, plain.copyWith(lineDiscountPercent: 100)),
          isTrue,
        );
      },
    );

    test('invoice-level discount needs permission; addition does not', () {
      double pct(bool add, BasketPricingPolicy p) =>
          BasketCheckout.allowedAdjustmentPercent(
            percent: 15,
            isAddition: add,
            policy: p,
          );
      expect(pct(false, cashier), 0);
      expect(pct(false, manager), 15);
      expect(pct(true, cashier), 15);
    });

    test('fails closed when no permission service is registered', () {
      GetIt.I.allowReassignment = true;
      if (GetIt.I.isRegistered<PermissionService>()) {
        GetIt.I.unregister<PermissionService>();
      }
      final p = BasketPricingPolicy.current();
      expect(p.canEditPrices, isFalse);
      expect(p.canApplyDiscounts, isFalse);
    });
  });

  group('BasketBloc enforces the policy (business logic)', () {
    late Directory tmp;
    final hive = HiveServiceImpl.instance;

    setUpAll(() async {
      tmp = await Directory.systemTemp.createTemp('basket_pricing');
      await HiveServiceImpl.initAt(tmp.path);
    });
    tearDownAll(() async {
      await Hive.close();
      try {
        await tmp.delete(recursive: true);
      } catch (_) {}
    });
    setUp(() => hive.clearBasket());

    Future<BasketBloc> loaded(BasketPricingPolicy policy) async {
      await hive.setBasketItemQuantity(_line(), 2);
      final bloc = BasketBloc(
        basketDataSource: BasketDataSourceImpl(hive),
        deleteBasketDataSource: DeleteBasketDataSourceImpl(hive),
        pricingPolicy: () => policy,
      );
      bloc.add(const FetchBasketItems());
      await bloc.stream.firstWhere((s) => s.status == Status.success);
      return bloc;
    }

    test('a cashier price edit is rejected and NOT persisted', () async {
      final bloc = await loaded(
        const BasketPricingPolicy(
          canEditPrices: false,
          canApplyDiscounts: false,
        ),
      );
      final item = bloc.state.items.single;
      bloc.add(
        EditBasketItem(item.copyWith(price: 0.01, priceAfterDiscount: 0.01)),
      );
      final s = await bloc.stream.firstWhere(
        (s) => s.metadata['action'] == 'edit_denied',
      );
      expect(s.items.single.price, 10);
      expect((await hive.getBasketItems()).single.price, 10);
      await bloc.close();
    });

    test('a cashier discount is rejected and NOT persisted', () async {
      final bloc = await loaded(
        const BasketPricingPolicy(
          canEditPrices: false,
          canApplyDiscounts: false,
        ),
      );
      final item = bloc.state.items.single;
      bloc.add(EditBasketItem(item.copyWith(lineDiscountPercent: 100)));
      await bloc.stream.firstWhere(
        (s) => s.metadata['action'] == 'edit_denied',
      );
      expect((await hive.getBasketItems()).single.lineDiscountPercent, isNull);
      await bloc.close();
    });

    test('a cashier quantity edit still works', () async {
      final bloc = await loaded(
        const BasketPricingPolicy(
          canEditPrices: false,
          canApplyDiscounts: false,
        ),
      );
      final item = bloc.state.items.single;
      bloc.add(EditBasketItem(item.copyWith(salesQuantity: 4)));
      await bloc.stream.firstWhere((s) => s.metadata['action'] == 'edit');
      expect((await hive.getBasketItems()).single.salesQuantity, 4);
      await bloc.close();
    });

    test('a full-access price edit is persisted', () async {
      final bloc = await loaded(
        const BasketPricingPolicy(canEditPrices: true, canApplyDiscounts: true),
      );
      final item = bloc.state.items.single;
      bloc.add(EditBasketItem(item.copyWith(price: 8, priceAfterDiscount: 8)));
      await bloc.stream.firstWhere((s) => s.metadata['action'] == 'edit');
      expect((await hive.getBasketItems()).single.price, 8);
      await bloc.close();
    });
  });
}
