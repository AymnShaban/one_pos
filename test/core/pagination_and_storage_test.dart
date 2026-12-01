import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/core/bloc/pagination_helper.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/features/sales/sales_imports.dart';

class _ListCubit extends Cubit<BaseState<int>> {
  _ListCubit() : super(const BaseState<int>());
}

class _FakeCache implements IPaginatedCache<int> {
  List<int> page = const [];
  bool throwOnRead = false;
  @override
  Future<void> cachePage(List<int> items, {String? cacheKey}) async =>
      page = List.of(items);
  @override
  Future<List<int>> getCachedPage({String? cacheKey}) async {
    if (throwOnRead) throw StateError('boom');
    return page;
  }

  @override
  Future<void> clearSavedKeys() async {}
}

PaginateFunc<int> _gated(Completer<Either<Failure, List<int>>> c) =>
    (page, limit, [params]) => c.future;

PaginateFunc<int> _now(List<int> data) =>
    (page, limit, [params]) async => Right(data);

class _FakeSalesDs implements SalesDataSource {
  int calls = 0;
  @override
  Future<Either<Failure, List<ItemModel>>> getProducts({
    required int page,
    required int limit,
    required int patternId,
    required int groupId,
  }) async {
    calls++;
    return Right(
      List.generate(
        20,
        (i) => const ItemModel.empty().copyWith(productId: i + 1),
      ),
    );
  }
}

void main() {
  group('PaginationHandler', () {
    late _ListCubit cubit;
    late _FakeCache cache;
    late PaginationHandler<int, _ListCubit> h;

    setUp(() {
      cubit = _ListCubit();
      cache = _FakeCache();
      h = PaginationHandler<int, _ListCubit>(
        bloc: cubit,
        pageSize: 2,
        cache: cache,
      );
    });
    tearDown(() => cubit.close());

    test(
      'API-006 a newer filter is not dropped and the stale one is ignored',
      () async {
        final a = Completer<Either<Failure, List<int>>>();
        final first = h.loadFirstPage(_gated(a));
        final second = h.loadFirstPage(_now([20]));
        await second;
        a.complete(const Right([10, 11]));
        await first;
        expect(cubit.state.items, [20]);
        expect(cubit.state.status, Status.success);
      },
    );

    test(
      'API-007 load-more is ignored while the first page is loading',
      () async {
        final a = Completer<Either<Failure, List<int>>>();
        final first = h.loadFirstPage(_gated(a));
        var moreCalls = 0;
        await h.fetchData((p, l, [x]) async {
          moreCalls++;
          return const Right([99]);
        });
        a.complete(const Right([1, 2]));
        await first;
        expect(moreCalls, 0);
        expect(cubit.state.items, [1, 2]);
      },
    );

    test('API-007 a load-more that lands after a reset is dropped', () async {
      await h.loadFirstPage(_now([1, 2]));
      final more = Completer<Either<Failure, List<int>>>();
      final pending = h.fetchData(_gated(more));
      await h.loadFirstPage(_now([7]));
      more.complete(const Right([3, 4]));
      await pending;
      expect(cubit.state.items, [7]);
    });

    test('API-009 a response after the bloc closed does not throw', () async {
      final a = Completer<Either<Failure, List<int>>>();
      final pending = h.loadFirstPage(_gated(a));
      await cubit.close();
      a.complete(const Right([1]));
      await expectLater(pending, completes);
    });

    test('API-003 failure falls back to the cached page', () async {
      cache.page = [5, 6];
      await h.loadFirstPage(
        (p, l, [x]) async => Left(NetworkFailure(message: 'offline')),
        cacheKey: 'k',
      );
      expect(cubit.state.status, Status.success);
      expect(cubit.state.items, [5, 6]);
    });

    test(
      'API-003 a broken cache still emits the failure (no frozen spinner)',
      () async {
        cache.throwOnRead = true;
        await h.loadFirstPage(
          (p, l, [x]) async => Left(NetworkFailure(message: 'offline')),
          cacheKey: 'k',
        );
        expect(cubit.state.status, Status.failure);
        await h.loadFirstPage(_now([1]));
        expect(cubit.state.items, [1]);
      },
    );

    test('API-011 removed items do not come back after load-more', () async {
      await h.loadFirstPage(_now([1, 2]));
      h.removeWhere((i) => i == 1);
      await h.fetchData(_now([3]));
      expect(cubit.state.items, [2, 3]);
    });
  });

  test('API-004 Sales load-more does not append the full list again', () async {
    final ds = _FakeSalesDs();
    final bloc = SalesBloc(dataSource: ds);
    bloc.add(const FilterByCategory(1));
    bloc.add(const SetActivePattern(1));
    await bloc.stream.firstWhere((s) => s.status == Status.success);
    bloc.add(const LoadMoreProducts());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state.items.length, 20);
    expect(ds.calls, 1);
    await bloc.close();
  });

  group('DB-001 operational Hive boxes are never deleted', () {
    late Directory tmp;
    setUpAll(() async {
      tmp = await Directory.systemTemp.createTemp('hive_db001');
      Hive.init(tmp.path);
      Hive.registerAdapter(_AlienAdapter());
      final inv = await Hive.openBox('invoice_box');
      await inv.put('current_invoice', _Alien('unsynced stock count'));
      final user = await Hive.openBox('user_box');
      await user.put('current_user', _Alien('old user'));
      await Hive.close();
      Hive.resetAdapters();
    });
    tearDownAll(() async {
      await Hive.close();
      try {
        await tmp.delete(recursive: true);
      } catch (_) {}
    });

    test(
      'invoice_box (stock-taking drafts) is kept on disk; user_box recreated',
      () async {
        final done = Completer<void>();
        runZonedGuarded(
          () async {
            await HiveServiceImpl.initAt(tmp.path);
            if (!done.isCompleted) done.complete();
          },
          (e, st) {
            if (e is! HiveError && !done.isCompleted) done.completeError(e, st);
          },
        );
        await done.future;
        expect(HiveServiceImpl.openFailures, contains('invoice_box'));
        expect(File('${tmp.path}/invoice_box.hive').existsSync(), isTrue);
        expect(
          File('${tmp.path}/invoice_box.hive').lengthSync(),
          greaterThan(0),
        );
        expect(HiveServiceImpl.instance.getUserModel(), isNull);

        expect(HiveServiceImpl.instance.getInvoiceLines(), isEmpty);

        await Hive.close();
        Hive.init(tmp.path);
        if (!Hive.isAdapterRegistered(_AlienAdapter().typeId)) {
          Hive.registerAdapter(_AlienAdapter());
        }
        final reopened = await Hive.openBox('invoice_box');
        expect(
          (reopened.get('current_invoice') as _Alien).text,
          'unsynced stock count',
        );
      },
    );
  });
}

class _Alien {
  _Alien(this.text);
  final String text;
}

class _AlienAdapter extends TypeAdapter<_Alien> {
  @override
  final int typeId = 200;
  @override
  _Alien read(BinaryReader reader) => _Alien(reader.readString());
  @override
  void write(BinaryWriter writer, _Alien obj) => writer.writeString(obj.text);
}
