import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/features/basket/basket_imports.dart';

class _GatedBasketDs implements BasketDataSource {
  final gates = <Completer<void>>[];
  List<ItemModel> stored = const [];
  int calls = 0;

  @override
  Future<Either<Failure, List<ItemModel>>> getBasketItems() async {
    calls++;
    final snapshot = List.of(stored);
    final gate = Completer<void>();
    gates.add(gate);
    await gate.future;
    return Right(snapshot);
  }

  @override
  Future<Either<Failure, void>> updateBasketItem(ItemModel item) async =>
      const Right(null);
}

class _NoDelete implements DeleteBasketDataSource {
  @override
  Future<Either<Failure, void>> deleteBasketItem(
    int productId,
    String barCode, {
    num? unitValue,
    bool matchUnit = false,
  }) async => const Right(null);

  @override
  Future<Either<Failure, void>> removeBasketLine(ItemModel item) async =>
      const Right(null);

  @override
  Future<Either<Failure, void>> clearBasket() async => const Right(null);
}

ItemModel _line(int id) =>
    const ItemModel.empty().copyWith(productId: id, barCode: 'B$id');

Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test('burst of basket fetches emits only the newest result', () async {
    final ds = _GatedBasketDs();
    final bloc = BasketBloc(
      basketDataSource: ds,
      deleteBasketDataSource: _NoDelete(),
    );
    addTearDown(bloc.close);
    final successes = <List<ItemModel>>[];
    final sub = bloc.stream
        .where((s) => s.status == Status.success)
        .listen((s) => successes.add(s.items));
    addTearDown(sub.cancel);

    ds.stored = [_line(1)];
    bloc.add(const FetchBasketItems());
    await _settle();
    ds.stored = [_line(1), _line(2)];
    bloc.add(const FetchBasketItems());
    bloc.add(const FetchBasketItems());
    await _settle();

    for (final g in ds.gates) {
      g.complete();
    }
    await _settle();

    expect(ds.calls, 3);
    expect(successes, hasLength(1));
    expect(successes.single.map((e) => e.productId), [1, 2]);
  });

  test('a refetch keeps the loaded lines in state while loading', () async {
    final ds = _GatedBasketDs()..stored = [_line(1)];
    final bloc = BasketBloc(
      basketDataSource: ds,
      deleteBasketDataSource: _NoDelete(),
    );
    addTearDown(bloc.close);
    bloc.add(const FetchBasketItems());
    await _settle();
    ds.gates.last.complete();
    await _settle();

    bloc.add(const FetchBasketItems());
    await _settle();
    expect(bloc.state.status, Status.loading);
    expect(bloc.state.items, isNotEmpty);
    ds.gates.last.complete();
    await _settle();
    expect(bloc.state.status, Status.success);
  });
}
