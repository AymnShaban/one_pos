import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/core/models/pagination_params.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';
import 'package:one_pos/features/stock_taking/presentation/manager/stock_items_bloc/stock_items_bloc.dart';

ItemModel _item(int id) =>
    const ItemModel.empty().copyWith(productId: id, barCode: 'B$id');

List<ItemModel> _range(int from, int count) =>
    List.generate(count, (i) => _item(from + i));

class _PagedDs implements ProductSearchDataSource {
  final calls = <String>[];
  final pages = <int, Either<Failure, List<ItemModel>>>{};
  int barcodeCalls = 0;
  Completer<void>? gate;

  @override
  Future<Either<Failure, List<ItemModel>>> searchProducts({
    required int page,
    required int limit,
    required int patternId,
    required String search,
  }) async {
    calls.add('$patternId|$search|$page/$limit');
    final g = gate;
    if (g != null) await g.future;
    return pages[page] ?? const Right([]);
  }

  @override
  Future<Either<Failure, List<ItemModel>>> getProductsByCategory({
    required int categoryId,
    required int branchId,
    required int customerId,
    required PaginationParams params,
  }) async => const Right([]);

  @override
  Future<Either<Failure, List<ItemModel>>> searchByBarcode(
    String barcode,
  ) async {
    barcodeCalls++;
    return const Right([]);
  }
}

Future<void> _settle() async {
  for (var i = 0; i < 6; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  const size = StockItemsBloc.pageSize;
  late _PagedDs ds;
  late StockItemsBloc bloc;

  setUp(() {
    ds = _PagedDs();
    bloc = StockItemsBloc(ds);
  });
  tearDown(() => bloc.close());

  test('loads the first page on request using server pagination', () async {
    ds.pages[1] = Right(_range(1, size));
    bloc.add(const StockItemsRequested());
    bloc.add(const StockItemsRequested());
    await _settle();
    expect(ds.calls, ['0||1/$size']);
    expect(bloc.state.status, Status.success);
    expect(bloc.state.items, hasLength(size));
    expect(ds.barcodeCalls, 0);
  });

  test('scrolling appends pages and stops on a short page', () async {
    ds.pages[1] = Right(_range(1, size));
    ds.pages[2] = Right(_range(100, 5));
    bloc.add(const StockItemsRequested());
    await _settle();
    bloc.add(const StockItemsNextPageRequested());
    await _settle();
    bloc.add(const StockItemsNextPageRequested());
    await _settle();
    expect(ds.calls, ['0||1/$size', '0||2/$size']);
    expect(bloc.state.items, hasLength(size + 5));
    expect(bloc.hasMore, isFalse);
  });

  test('overlapping next-page requests hit the server once', () async {
    ds.pages[1] = Right(_range(1, size));
    ds.pages[2] = Right(_range(100, size));
    bloc.add(const StockItemsRequested());
    await _settle();
    ds.gate = Completer<void>();
    bloc.add(const StockItemsNextPageRequested());
    bloc.add(const StockItemsNextPageRequested());
    bloc.add(const StockItemsNextPageRequested());
    await _settle();
    ds.gate!.complete();
    await _settle();
    expect(ds.calls, ['0||1/$size', '0||2/$size']);
    expect(bloc.state.items, hasLength(size * 2));
  });

  test(
    'drops duplicates across pages and stops on an all-duplicate page',
    () async {
      ds.pages[1] = Right(_range(1, size));
      ds.pages[2] = Right([..._range(size - 4, 5), ..._range(500, size - 5)]);
      ds.pages[3] = Right(_range(1, size));
      bloc.add(const StockItemsRequested());
      await _settle();
      bloc.add(const StockItemsNextPageRequested());
      await _settle();
      expect(bloc.state.items, hasLength(size * 2 - 5));
      bloc.add(const StockItemsNextPageRequested());
      await _settle();
      expect(bloc.state.items, hasLength(size * 2 - 5));
      final keys = bloc.state.items.map((e) => e.productId).toSet();
      expect(keys, hasLength(bloc.state.items.length));
      expect(bloc.hasMore, isFalse);
    },
  );

  test('next-page failure keeps the list and only retries on demand', () async {
    ds.pages[1] = Right(_range(1, size));
    ds.pages[2] = Left(ServerFailure(message: 'boom'));
    bloc.add(const StockItemsRequested());
    await _settle();
    bloc.add(const StockItemsNextPageRequested());
    await _settle();
    expect(bloc.state.items, hasLength(size));
    expect(bloc.state.hasLoadMoreError, isTrue);
    bloc.add(const StockItemsNextPageRequested());
    await _settle();
    expect(ds.calls, hasLength(2));
    ds.pages[2] = Right(_range(100, 3));
    bloc.add(const StockItemsNextPageRequested(retry: true));
    await _settle();
    expect(ds.calls.last, '0||2/$size');
    expect(bloc.state.items, hasLength(size + 3));
    expect(bloc.state.hasLoadMoreError, isFalse);
  });

  test('first-page failure shows an error and retry reloads', () async {
    ds.pages[1] = Left(ServerFailure(message: 'offline'));
    bloc.add(const StockItemsRequested());
    await _settle();
    expect(bloc.state.status, Status.failure);
    expect(bloc.state.errorMessage, 'offline');
    ds.pages[1] = Right(_range(1, 4));
    bloc.add(const StockItemsRequested());
    await _settle();
    expect(bloc.state.status, Status.success);
    expect(bloc.state.items, hasLength(4));
  });

  test('empty catalogue is a successful empty state', () async {
    bloc.add(const StockItemsRequested());
    await _settle();
    expect(bloc.state.isEmpty, isTrue);
    bloc.add(const StockItemsNextPageRequested());
    await _settle();
    expect(ds.calls, hasLength(1));
  });
}
