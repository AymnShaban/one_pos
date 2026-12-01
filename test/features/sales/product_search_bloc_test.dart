import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/core/models/pagination_params.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';
import 'package:one_pos/features/sales/sales_imports.dart';

class _GatedSearchDs implements ProductSearchDataSource {
  final calls = <String>[];
  final gates = <String, Completer<void>>{};

  @override
  Future<Either<Failure, List<ItemModel>>> searchProducts({
    required int page,
    required int limit,
    required int patternId,
    required String search,
  }) async {
    calls.add('$search@$page/$limit');
    final gate = gates[search];
    if (gate != null) await gate.future;
    final count = page == 1 ? limit : 3;
    return Right(
      List.generate(
        count,
        (i) => const ItemModel.empty().copyWith(productId: page * 1000 + i),
      ),
    );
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
  ) async => const Right([]);
}

Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late _GatedSearchDs ds;
  late ProductSearchBloc bloc;

  setUp(() {
    ds = _GatedSearchDs();
    bloc = ProductSearchBloc(dataSource: ds, patternId: 7);
  });
  tearDown(() => bloc.close());

  test('requests the first page with server pagination params', () async {
    bloc.add(const SearchProducts('cola'));
    await _settle();
    expect(ds.calls, ['cola@1/15']);
    expect(bloc.state.status, Status.success);
    expect(bloc.state.items, hasLength(15));
  });

  test('load more requests the next page and appends it', () async {
    bloc.add(const SearchProducts('cola'));
    await _settle();
    bloc.add(const LoadMoreSearchResults());
    await _settle();
    expect(ds.calls, ['cola@1/15', 'cola@2/15']);
    expect(bloc.state.items, hasLength(18));
    bloc.add(const LoadMoreSearchResults());
    await _settle();
    expect(ds.calls, hasLength(2));
  });

  test('a response for a cleared query never replaces the empty state', () async {
    ds.gates['cola'] = Completer<void>();
    bloc.add(const SearchProducts('cola'));
    await _settle();
    bloc.add(const SearchProducts('  '));
    await _settle();
    expect(bloc.state.items, isEmpty);
    ds.gates['cola']!.complete();
    await _settle();
    expect(bloc.state.status, Status.success);
    expect(bloc.state.items, isEmpty);
  });

  test('an older query response never overwrites a newer one', () async {
    ds.gates['co'] = Completer<void>();
    bloc.add(const SearchProducts('co'));
    await _settle();
    bloc.add(const SearchProducts('cola'));
    await _settle();
    final fresh = bloc.state.items;
    ds.gates['co']!.complete();
    await _settle();
    expect(bloc.state.items, same(fresh));
    expect(ds.calls, ['co@1/15', 'cola@1/15']);
  });

  test('repeating the same query does not refetch', () async {
    bloc.add(const SearchProducts('cola'));
    await _settle();
    bloc.add(const SearchProducts(' cola '));
    await _settle();
    expect(ds.calls, ['cola@1/15']);
    bloc.add(const SearchProducts(''));
    bloc.add(const SearchProducts('cola'));
    await _settle();
    expect(ds.calls, ['cola@1/15', 'cola@1/15']);
  });
}
