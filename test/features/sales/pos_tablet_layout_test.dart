import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/core/permissions/permissions.dart';
import 'package:one_pos/core/storage/hive/hive_service_impl.dart'
    show IUserCache;
import 'package:one_pos/core/widgets/product/product_tile_metrics.dart';
import 'package:one_pos/core/widgets/product/product_item_selector.dart';
import 'package:one_pos/features/auth/data/models/user_model.dart';
import 'package:one_pos/features/basket/basket_imports.dart';
import 'package:one_pos/features/basket/presentation/widgets/basket_pos_summary_widgets/editable_small_box.dart';
import 'package:one_pos/features/home/home_imports.dart';
import 'package:one_pos/features/invoice_setup/invoice_setup_imports.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';
import 'package:one_pos/features/sales/sales_imports.dart';

import '../../helpers/pump_app.dart';
import 'pos_fixtures.dart';

class _Sales extends Fake implements SalesDataSource {
  @override
  Future<Either<Failure, List<ItemModel>>> getProducts({
    required int page,
    required int limit,
    required int patternId,
    required int groupId,
  }) async => Right(posSampleProducts(copies: 8));
}

class _Categories extends Fake implements SalesCategoryDataSource {
  @override
  Future<Either<Failure, List<SalesCategoryModel>>> getCategories() async =>
      const Right([]);
}

class _Branches extends Fake implements BranchDataSource {
  @override
  Future<Either<Failure, List<BranchModel>>> getBranches() async =>
      const Right([]);
}

class _Setup extends Fake implements InvoiceSetupDataSource {
  @override
  Future<Either<Failure, List<InvoicePatternModel>>> getPatternsByBranch(
    int branchId,
  ) async => const Right([]);
  @override
  Future<Either<Failure, List<CurrencyModel>>> getCurrencies() async =>
      const Right([
        CurrencyModel(
          currencyId: 1,
          currencyArName: 'دينار كويتي',
          currencyEnName: 'Kuwaiti dinar',
          currencySymbol: 'KWD',
          isDefault: true,
        ),
      ]);
}

class _Basket extends Fake implements BasketDataSource {
  @override
  Future<Either<Failure, List<ItemModel>>> getBasketItems() async => Right([
    posSampleProducts()[0].copyWith(salesQuantity: 2),
    posSampleProducts()[3].copyWith(salesQuantity: 1),
  ]);
  @override
  Future<Either<Failure, void>> updateBasketItem(ItemModel item) async =>
      const Right(null);
}

class _PayWays extends Fake implements PayWaysDataSource {
  @override
  Future<Either<Failure, List<PayWayModel>>> getPayWays() async =>
      const Right([]);
}

class _Dashboard extends Fake implements DashboardDataSource {}

class _NewInvoice extends Fake implements NewInvoiceDataSource {}

class _UserCache extends Fake implements IUserCache {
  _UserCache(this.user);
  final UserModel user;
  @override
  UserModel? getUserModel() => user;
}

class _Blocs {
  final basket = BasketBloc(
    basketDataSource: _Basket(),
    deleteBasketDataSource: FakeDeleteBasketDataSource(),
  );
  final addToBasket = testAddToBasketBloc();
  final sales = SalesBloc(dataSource: _Sales());
  final home = HomeBloc(dashboard: _Dashboard());

  void register(GetIt getIt, TestUser user) {
    getIt
      ..registerSingleton<BasketBloc>(basket)
      ..registerSingleton<AddToBasketBloc>(addToBasket)
      ..registerSingleton<IUserCache>(_UserCache(testUserModel(user)))
      ..registerFactory<PayWaysBloc>(() => PayWaysBloc(dataSource: _PayWays()))
      ..registerFactory<NewInvoiceBloc>(
        () => NewInvoiceBloc(dataSource: _NewInvoice()),
      );
  }

  Widget host() => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: home),
      BlocProvider.value(value: sales),
      BlocProvider(create: (_) => SalesBranchBloc(dataSource: _Branches())),
      BlocProvider(create: (_) => InvoiceSetupBloc(dataSource: _Setup())),
      BlocProvider(create: (_) => SalesCategoryBloc(dataSource: _Categories())),
      BlocProvider.value(value: basket),
    ],
    child: const SalesTab(),
  );
}

Future<_Blocs> _pumpSales(
  WidgetTester tester, {
  required Size size,
  Locale locale = const Locale('en'),
  double textScale = 1.0,
  TestUser user = TestUser.fullAccess,
  EdgeInsets? keyboard,
}) async {
  final blocs = _Blocs();
  await pumpApp(
    tester,
    blocs.host(),
    size: size,
    locale: locale,
    textScale: textScale,
    user: user,
    keyboard: keyboard,
    registerDependencies: (getIt) => blocs.register(getIt, user),
  );
  blocs.sales
    ..add(const SetActivePattern(1))
    ..add(const FilterByCategory(1));
  await tester.pumpAndSettle();
  return blocs;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() async => GetIt.I.reset());

  group('every viewport × locale × text scale', () {
    for (final viewport in testViewports.entries) {
      for (final locale in const [Locale('en'), Locale('ar'), Locale('fr')]) {
        for (final scale in const [1.0, 1.25]) {
          testWidgets('${viewport.key} · ${locale.languageCode} · x$scale', (
            tester,
          ) async {
            final size = viewport.value;
            await _pumpSales(
              tester,
              size: size,
              locale: locale,
              textScale: scale,
            );
            expect(takeLayoutErrors(tester), isEmpty);

            final split = size.width >= 840;
            expect(
              find.byType(BasketPanel),
              split ? findsOneWidget : findsNothing,
            );
            expect(
              find.byType(BasketBottomBar),
              split ? findsNothing : findsOneWidget,
            );

            final tiles = find.byType(ProductItemSelector);
            await tester.scrollUntilVisible(
              tiles.first,
              200,
              scrollable: find.byType(Scrollable).first,
            );
            await tester.pumpAndSettle();
            expect(takeLayoutErrors(tester), isEmpty);
            expect(tiles, findsWidgets);
            final first = tester.getRect(tiles.at(0));
            final second = tester.getRect(tiles.at(1));
            expect(
              first.top,
              closeTo(second.top, 0.5),
              reason: 'at least two columns',
            );
            expect(
              first.width,
              lessThanOrEqualTo(ProductTileMetrics.maxTileWidth + 0.5),
              reason: 'tiles never stretch; columns are added instead',
            );

            final add = find.descendant(
              of: tiles.at(0),
              matching: find.byIcon(Icons.add),
            );
            final addRect = tester.getRect(add.first);
            expect(first.inflate(0.5).contains(addRect.topLeft), isTrue);
            expect(first.inflate(0.5).contains(addRect.bottomRight), isTrue);

            if (split) {
              expect(
                find.descendant(
                  of: find.byType(BasketPanel),
                  matching: find.byType(ProductBasketItem),
                ),
                findsNWidgets(2),
              );
              expect(
                tester.getRect(find.byType(BasketPanel)).width,
                inInclusiveRange(
                  PosSplitLayout.minBasketWidth,
                  PosSplitLayout.maxBasketWidth,
                ),
              );
            }
          });
        }
      }
    }
  });

  testWidgets('rotation keeps the product list position and the basket', (
    tester,
  ) async {
    final blocs = await _pumpSales(tester, size: const Size(1280, 800));
    expect(find.byType(BasketPanel), findsOneWidget);

    final scrollable = find.byType(Scrollable).first;
    await tester.drag(scrollable, const Offset(0, -300));
    await tester.pumpAndSettle();
    final offset = tester.state<ScrollableState>(scrollable).position.pixels;
    expect(offset, greaterThan(0));

    tester.view.physicalSize = const Size(800, 1280) * 2;
    await tester.pumpAndSettle();
    expect(takeLayoutErrors(tester), isEmpty);
    expect(find.byType(BasketPanel), findsNothing);
    expect(find.byType(BasketBottomBar), findsOneWidget);
    expect(
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels,
      offset,
      reason: 'the product list was moved, not rebuilt',
    );

    tester.view.physicalSize = const Size(1280, 800) * 2;
    await tester.pumpAndSettle();
    expect(find.byType(BasketPanel), findsOneWidget);
    expect(blocs.basket.state.items, hasLength(2));
    expect(find.byType(ProductBasketItem), findsNWidgets(2));
  });

  testWidgets('keyboard open on a tablet in landscape: no overflow', (
    tester,
  ) async {
    await _pumpSales(
      tester,
      size: const Size(1280, 800),
      keyboard: const EdgeInsets.only(bottom: 300),
    );
    expect(takeLayoutErrors(tester), isEmpty);
    expect(find.byType(BasketPanel), findsOneWidget);
  });

  group('permissions are unchanged by the tablet layout', () {
    int editableBoxes(WidgetTester tester) => find
        .descendant(
          of: find.byType(ProductBasketItem),
          matching: find.byType(EditableSmallBox),
        )
        .evaluate()
        .length;

    for (final size in const [Size(1280, 800), Size(1024, 768)]) {
      testWidgets('FullAccess edits price, discount and quantity · $size', (
        tester,
      ) async {
        await _pumpSales(tester, size: size);
        expect(editableBoxes(tester), 2 * 3);
        expect(find.byType(PriceGuard), findsWidgets);
        expect(find.textContaining('12.50'), findsWidgets);
      });

      testWidgets('restricted cashier edits quantity only · $size', (
        tester,
      ) async {
        await _pumpSales(tester, size: size, user: TestUser.restricted);
        expect(editableBoxes(tester), 2 * 1);
        expect(
          find.textContaining('12.50'),
          findsWidgets,
          reason: 'prices are still shown',
        );
      });

      testWidgets('without showPrice prices are masked · $size', (
        tester,
      ) async {
        await _pumpSales(tester, size: size, user: TestUser.restrictedNoPrices);
        expect(editableBoxes(tester), 2 * 1);
        expect(find.textContaining('12.50'), findsNothing);
        expect(takeLayoutErrors(tester), isEmpty);
      });
    }
  });

  group('phone basket flow', () {
    testWidgets(
      'a double tap on the basket bar opens ONE basket; back reopens',
      (tester) async {
        await _pumpSales(tester, size: const Size(360, 800));
        final bar = find.byType(BasketBottomBar);
        await tester.tap(bar);
        await tester.tap(bar, warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.byType(BasketScreen), findsOneWidget);
        expect(takeLayoutErrors(tester), isEmpty);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(BasketScreen), findsNothing);
        expect(find.byType(SalesTab), findsOneWidget);

        await tester.tap(bar);
        await tester.pumpAndSettle();
        expect(find.byType(BasketScreen), findsOneWidget);
      },
    );

    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets('basket screen with the keyboard open: no overflow, checkout '
          'reachable (${locale.languageCode})', (tester) async {
        await _pumpSales(
          tester,
          size: const Size(360, 800),
          locale: locale,
          keyboard: const EdgeInsets.only(bottom: 300),
        );
        await tester.tap(find.byType(BasketBottomBar));
        await tester.pumpAndSettle();
        expect(takeLayoutErrors(tester), isEmpty);
        final scrollable = find
            .descendant(
              of: find.byType(BasketScreen),
              matching: find.byType(Scrollable),
            )
            .first;
        final checkout = find.byIcon(Icons.payment_rounded);
        await tester.scrollUntilVisible(checkout, 120, scrollable: scrollable);
        await tester.pump();
        expect(
          isFullyVisible(tester, checkout),
          isTrue,
          reason: 'checkout stays reachable above the keyboard',
        );
        expect(takeLayoutErrors(tester), isEmpty);
      });
    }
  });

  // POS-009: the basket bar total and the checkout amounts (paid / unpaid and
  // the "paid" hint that pre-fills the remaining amount) follow showPrice.
  for (final user in [TestUser.fullAccess, TestUser.restrictedNoPrices]) {
    testWidgets('basket bar and checkout amounts follow showPrice '
        '(${user.name})', (tester) async {
      final blocs = await _pumpSales(
        tester,
        size: const Size(360, 800),
        user: user,
      );
      final visible = user == TestUser.fullAccess;
      final subtotal = BasketCheckout.subtotal(
        blocs.basket.state.items,
      ).toStringAsFixed(2);

      final bar = find.byType(BasketBottomBar);
      expect(
        find.descendant(of: bar, matching: find.textContaining(subtotal)),
        visible ? findsOneWidget : findsNothing,
      );
      expect(
        find.descendant(of: bar, matching: find.text(kMaskedPrice)),
        visible ? findsNothing : findsOneWidget,
      );

      await tester.tap(bar);
      await tester.pumpAndSettle();
      final basket = find.byType(BasketScreen);
      expect(basket, findsOneWidget);
      expect(
        find.descendant(of: basket, matching: find.textContaining(subtotal)),
        visible ? findsWidgets : findsNothing,
        reason: 'unpaid amount and the paid-field hint',
      );
      if (!visible) {
        expect(
          find.descendant(of: basket, matching: find.text(kMaskedPrice)),
          findsWidgets,
        );
      }
      expect(takeLayoutErrors(tester), isEmpty);
    });
  }

  testWidgets('the basket bar shows the selected currency, like the tiles', (
    tester,
  ) async {
    await _pumpSales(tester, size: const Size(360, 800));
    final bar = find.byType(BasketBottomBar);
    expect(
      find.descendant(of: bar, matching: find.textContaining('KWD')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: bar, matching: find.textContaining('EGP')),
      findsNothing,
    );
  });
}
