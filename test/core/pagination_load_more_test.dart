import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/bloc/pagination_helper.dart';
import 'package:one_pos/core/utils/helper.dart';

class _ListCubit extends Cubit<BaseState<int>> {
  _ListCubit() : super(const BaseState<int>());
}

class _NoCache implements IPaginatedCache<int> {
  @override
  Future<void> cachePage(List<int> items, {String? cacheKey}) async {}
  @override
  Future<List<int>> getCachedPage({String? cacheKey}) async => const [];
  @override
  Future<void> clearSavedKeys() async {}
}

class _Server {
  final pages = <int, List<int>>{
    1: [1, 2],
    2: [3, 4],
    3: [5],
  };
  final requested = <int>[];
  final failPages = <int>{};
  Completer<void>? gate;

  Future<Either<Failure, List<int>>> call(
    int page,
    int limit, [
    Map<String, dynamic>? params,
  ]) async {
    requested.add(page);
    if (gate != null) await gate!.future;
    if (failPages.contains(page)) return Left(ServerFailure(message: 'down'));
    return Right(pages[page] ?? const []);
  }
}

void main() {
  late _ListCubit cubit;
  late _Server server;
  late PaginationHandler<int, _ListCubit> h;

  setUp(() {
    cubit = _ListCubit();
    server = _Server();
    h = PaginationHandler<int, _ListCubit>(
      bloc: cubit,
      pageSize: 2,
      cache: _NoCache(),
    );
  });
  tearDown(() => cubit.close());

  test('pages load in order without duplicates and stop at the end', () async {
    await h.loadFirstPage(server.call);
    await h.fetchData(server.call);
    await h.fetchData(server.call);
    await h.fetchData(server.call);
    expect(cubit.state.items, [1, 2, 3, 4, 5]);
    expect(server.requested, [1, 2, 3]);
    expect(h.hasMoreData, isFalse);
  });

  test(
    'a failed next page keeps the loaded items and retries the same page',
    () async {
      await h.loadFirstPage(server.call);
      server.failPages.add(2);
      await h.fetchData(server.call);
      expect(cubit.state.status, Status.success);
      expect(cubit.state.items, [1, 2]);
      expect(cubit.state.hasLoadMoreError, isTrue);
      expect(h.currentPage, 2);

      server.failPages.clear();
      await h.fetchData(server.call);
      expect(cubit.state.items, [1, 2, 3, 4]);
      expect(cubit.state.hasLoadMoreError, isFalse);
      expect(server.requested, [1, 2, 2]);
    },
  );

  test('a failed first page is a failure state', () async {
    server.failPages.add(1);
    await h.loadFirstPage(server.call);
    expect(cubit.state.status, Status.failure);
    expect(cubit.state.items, isEmpty);
  });

  test('simultaneous load-more requests send one request', () async {
    await h.loadFirstPage(server.call);
    server.gate = Completer<void>();
    final a = h.fetchData(server.call);
    final b = h.fetchData(server.call);
    server.gate!.complete();
    await Future.wait([a, b]);
    expect(server.requested, [1, 2]);
    expect(cubit.state.items, [1, 2, 3, 4]);
  });

  test('refresh resets the page and replaces the list', () async {
    await h.loadFirstPage(server.call);
    await h.fetchData(server.call);
    await h.loadFirstPage(server.call);
    expect(h.currentPage, 2);
    expect(cubit.state.items, [1, 2]);
    expect(h.hasMoreData, isTrue);
  });

  test('the caller params map is not mutated', () async {
    await h.loadFirstPage(server.call);
    final params = <String, dynamic>{'q': '', 'id': 3, 'x': null};
    await h.fetchData(server.call, params: params);
    expect(params.keys, containsAll(['q', 'id', 'x']));
  });
}
