import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/features/basket/basket_imports.dart';

import '../../helpers/pump_app.dart';
import '../sales/pos_fixtures.dart';

bool _sameLine(ItemModel a, ItemModel b) =>
    a.productId == b.productId &&
    a.barCode == b.barCode &&
    (a.unitValue ?? 1) == (b.unitValue ?? 1);

class _Store implements BasketDataSource {
  _Store(this.stored);

  List<ItemModel> stored;

  @override
  Future<Either<Failure, List<ItemModel>>> getBasketItems() async =>
      Right(List.of(stored));

  @override
  Future<Either<Failure, void>> updateBasketItem(ItemModel item) async =>
      const Right(null);
}

class _Deleter implements DeleteBasketDataSource {
  _Deleter(this.store);

  final _Store store;
  bool fail = false;
  Completer<void>? gate;
  int removeCalls = 0;

  @override
  Future<Either<Failure, void>> removeBasketLine(ItemModel item) async {
    removeCalls++;
    final pending = gate;
    if (pending != null) await pending.future;
    if (fail) return Left(CacheFailure(message: 'storage failed'));
    store.stored = store.stored.where((it) => !_sameLine(it, item)).toList();
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> deleteBasketItem(
    int productId,
    String barCode, {
    num? unitValue,
    bool matchUnit = false,
  }) async => const Right(null);

  @override
  Future<Either<Failure, void>> clearBasket() async => const Right(null);
}

ItemModel _line(int i, {num? unit}) => posSampleProducts()[0].copyWith(
  productId: 1000 + i,
  barCode: 'L$i',
  salesQuantity: 2,
  unitValue: unit,
);

class _Harness {
  _Harness(this.basket, this.store, this.deleter);

  final BasketBloc basket;
  final _Store store;
  final _Deleter deleter;
}

Future<_Harness> _pump(WidgetTester tester, List<ItemModel> lines) async {
  final store = _Store(List.of(lines));
  final deleter = _Deleter(store);
  final basket = BasketBloc(
    basketDataSource: store,
    deleteBasketDataSource: deleter,
  );
  await pumpApp(
    tester,
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: basket),
        BlocProvider.value(value: testAddToBasketBloc()),
      ],
      child: const Scaffold(
        body: CustomScrollView(slivers: [BasketLinesSliver()]),
      ),
    ),
  );
  basket.add(const FetchBasketItems());
  await tester.pumpAndSettle();
  return _Harness(basket, store, deleter);
}

Finder _row(ItemModel item) => find.byWidgetPredicate(
  (w) => w is ProductBasketItem && w.key == ProductBasketItem.lineKey(item),
);

Future<void> _swipe(WidgetTester tester, ItemModel item) async {
  final rect = tester.getRect(
    find.descendant(of: _row(item), matching: find.byType(Dismissible)),
  );
  final gesture = await tester.startGesture(
    Offset(rect.left + 30, rect.center.dy),
  );
  for (var i = 0; i < 12; i++) {
    await gesture.moveBy(const Offset(-50, 0));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

Future<void> _answer(WidgetTester tester, {required bool delete}) async {
  final buttons = find.descendant(
    of: find.byType(AlertDialog),
    matching: find.byType(TextButton),
  );
  await tester.tap(delete ? buttons.last : buttons.first);
  await tester.pumpAndSettle();
}

List<String> _codes(BasketBloc basket) =>
    basket.state.items.map((it) => it.barCode).toList();

void main() {
  tearDown(() async => GetIt.I.reset());

  testWidgets('first, middle and last rows are swiped away cleanly', (
    tester,
  ) async {
    final lines = List.generate(5, _line);
    final h = await _pump(tester, lines);

    await _swipe(tester, lines[0]);
    await _answer(tester, delete: true);
    expect(tester.takeException(), isNull);
    expect(_codes(h.basket), ['L1', 'L2', 'L3', 'L4']);

    await _swipe(tester, lines[2]);
    await _answer(tester, delete: true);
    expect(tester.takeException(), isNull);
    expect(_codes(h.basket), ['L1', 'L3', 'L4']);

    await _swipe(tester, lines[4]);
    await _answer(tester, delete: true);
    expect(tester.takeException(), isNull);
    expect(_codes(h.basket), ['L1', 'L3']);

    expect(_row(lines[0]), findsNothing);
    expect(_row(lines[2]), findsNothing);
    expect(_row(lines[4]), findsNothing);
    expect(_row(lines[1]), findsOneWidget);
    expect(_row(lines[3]), findsOneWidget);
    expect(h.store.stored.map((it) => it.barCode), ['L1', 'L3']);
    expect(h.deleter.removeCalls, 3);
  });

  testWidgets('cancelling keeps the row without touching storage', (
    tester,
  ) async {
    final lines = List.generate(3, _line);
    final h = await _pump(tester, lines);

    await _swipe(tester, lines[1]);
    await _answer(tester, delete: false);

    expect(tester.takeException(), isNull);
    expect(_row(lines[1]), findsOneWidget);
    expect(_codes(h.basket), ['L0', 'L1', 'L2']);
    expect(h.deleter.removeCalls, 0);
  });

  testWidgets('a storage failure restores the row in its original place', (
    tester,
  ) async {
    final lines = List.generate(3, _line);
    final h = await _pump(tester, lines);
    h.deleter.fail = true;

    await _swipe(tester, lines[1]);
    await _answer(tester, delete: true);

    expect(tester.takeException(), isNull);
    expect(h.basket.state.status, Status.failure);
    expect(_codes(h.basket), ['L0', 'L1', 'L2']);
    expect(h.basket.state.items[1].salesQuantity, 2);
    expect(_row(lines[1]), findsOneWidget);
    expect(h.store.stored, hasLength(3));
  });

  testWidgets('the same product in two units is removed one line at a time', (
    tester,
  ) async {
    final piece = _line(7);
    final box = _line(7, unit: 12);
    final h = await _pump(tester, [piece, box]);

    expect(_row(piece), findsOneWidget);
    expect(_row(box), findsOneWidget);

    await _swipe(tester, box);
    await _answer(tester, delete: true);

    expect(tester.takeException(), isNull);
    expect(h.basket.state.items, hasLength(1));
    expect(h.basket.state.items.single.unitValue, isNull);
    expect(_row(piece), findsOneWidget);
  });

  testWidgets('rebuilds and a stale fetch during deletion do not revive it', (
    tester,
  ) async {
    final lines = List.generate(3, _line);
    final h = await _pump(tester, lines);
    h.deleter.gate = Completer<void>();

    await _swipe(tester, lines[0]);
    await _answer(tester, delete: true);
    expect(tester.takeException(), isNull);
    expect(_codes(h.basket), ['L1', 'L2']);

    h.basket.add(EditBasketItem(lines[1].copyWith(salesQuantity: 5)));
    h.basket.add(const FetchBasketItems());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    h.deleter.gate!.complete();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(_codes(h.basket), ['L1', 'L2']);
    expect(_row(lines[0]), findsNothing);
    expect(h.store.stored.map((it) => it.barCode), ['L1', 'L2']);
  });

  test('duplicate removal events delete the line only once', () async {
    final lines = List.generate(3, _line);
    final store = _Store(List.of(lines));
    final deleter = _Deleter(store);
    final basket = BasketBloc(
      basketDataSource: store,
      deleteBasketDataSource: deleter,
    );
    basket.add(const FetchBasketItems());
    await basket.stream.firstWhere((s) => s.items.length == 3);

    basket
      ..add(RemoveBasketLine(lines[1]))
      ..add(RemoveBasketLine(lines[1]));
    await pumpEventQueue();

    expect(deleter.removeCalls, 1);
    expect(basket.state.items.map((it) => it.barCode), ['L0', 'L2']);
    final total = basket.state.items.fold<double>(
      0,
      (sum, it) => sum + it.totalSplitPrice,
    );
    expect(total, lines[0].totalSplitPrice + lines[2].totalSplitPrice);
    await basket.close();
  });
}
