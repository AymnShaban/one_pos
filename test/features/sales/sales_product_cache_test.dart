import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/features/sales/sales_imports.dart';

class _CountingSalesDs implements SalesDataSource {
  final calls = <String>[];
  bool fail = false;

  @override
  Future<Either<Failure, List<ItemModel>>> getProducts({
    required int page,
    required int limit,
    required int patternId,
    required int groupId,
  }) async {
    calls.add('$patternId:$groupId');
    if (fail) return Left(ServerFailure(message: 'offline'));
    return Right([
      const ItemModel.empty().copyWith(productId: groupId * 100 + 1),
      const ItemModel.empty().copyWith(productId: groupId * 100 + 2),
    ]);
  }
}

Future<void> _run(SalesBloc bloc, SalesEvent event) async {
  final done = bloc.stream.firstWhere(
    (s) => s.status == Status.success || s.status == Status.failure,
  );
  bloc.add(event);
  await done;
  await Future<void>.delayed(Duration.zero);
}

void main() {
  late DateTime now;
  late _CountingSalesDs ds;
  late SalesBloc bloc;

  setUp(() {
    now = DateTime(2026, 11, 30, 9);
    ds = _CountingSalesDs();
    bloc = SalesBloc(dataSource: ds, clock: () => now);
  });

  tearDown(() => bloc.close());

  Future<void> select(int group) => _run(bloc, FilterByCategory(group));

  test(
    'revisiting a category within the TTL does not download it again',
    () async {
      bloc.add(const SetActivePattern(7));
      await select(1);
      await select(2);
      await select(1);
      expect(ds.calls, ['7:1', '7:2']);
      expect(bloc.state.items.first.productId, 101);
    },
  );

  test('an expired entry is fetched again', () async {
    bloc.add(const SetActivePattern(7));
    await select(1);
    await select(2);
    now = now.add(SalesBloc.productCacheTtl + const Duration(seconds: 1));
    await select(1);
    expect(ds.calls, ['7:1', '7:2', '7:1']);
  });

  test('ReloadProducts always goes to the server', () async {
    bloc.add(const SetActivePattern(7));
    await select(1);
    await _run(bloc, const ReloadProducts());
    expect(ds.calls, ['7:1', '7:1']);
  });

  test(
    'failures are not cached and the same pattern+group is retried',
    () async {
      bloc.add(const SetActivePattern(7));
      ds.fail = true;
      await select(1);
      expect(bloc.state.status, Status.failure);
      ds.fail = false;
      await select(2);
      await select(1);
      expect(ds.calls, ['7:1', '7:2', '7:1']);
      expect(bloc.state.status, Status.success);
    },
  );

  test('a different pattern is a different cache entry', () async {
    bloc.add(const SetActivePattern(7));
    await select(1);
    await _run(bloc, const SetActivePattern(8));
    expect(ds.calls, ['7:1', '8:1']);
  });

  test('the cache is bounded', () async {
    bloc.add(const SetActivePattern(7));
    for (var g = 1; g <= SalesBloc.productCacheEntries + 1; g++) {
      await select(g);
    }
    ds.calls.clear();
    await select(1);
    expect(ds.calls, ['7:1']);
  });

  test('an expired list is shown when the refresh fails offline', () async {
    bloc.add(const SetActivePattern(7));
    await select(1);
    await select(2);
    now = now.add(SalesBloc.productCacheTtl * 4);
    ds.fail = true;
    await select(1);
    expect(bloc.state.status, Status.success);
    expect(bloc.state.items.first.productId, 101);
    expect(ds.calls.last, '7:1');
    expect(
      bloc.state.metadata[SalesBloc.staleSinceKey],
      DateTime(2026, 11, 30, 9),
    );

    ds.fail = false;
    await _run(bloc, const RetryProducts());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.status, Status.success);
    expect(bloc.state.metadata[SalesBloc.staleSinceKey], isNull);
    expect(ds.calls, ['7:1', '7:2', '7:1', '7:1']);
  });

  test(
    'a retry that still fails keeps the stale marker, never fresh',
    () async {
      bloc.add(const SetActivePattern(7));
      await select(1);
      now = now.add(SalesBloc.productCacheTtl * 2);
      ds.fail = true;
      await _run(bloc, const RetryProducts());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.metadata[SalesBloc.staleSinceKey], isNotNull);
    },
  );

  test('a fresh load carries no stale marker', () async {
    bloc.add(const SetActivePattern(7));
    await select(1);
    expect(bloc.state.metadata[SalesBloc.staleSinceKey], isNull);
  });

  test('retry (ReloadProducts) never shows stale data on failure', () async {
    bloc.add(const SetActivePattern(7));
    await select(1);
    ds.fail = true;
    await _run(bloc, const ReloadProducts());
    expect(bloc.state.status, Status.failure);
  });
}
