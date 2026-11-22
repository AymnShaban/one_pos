import '../services/service_locator/services_imports.dart';
import 'helper.dart';

/// Shared first-page / load-more logic for paginated blocs.
///
/// Concurrency rules (API-003/006/007/009):
/// * Every [loadFirstPage] starts a new *generation*. A response that belongs
///   to an older generation (a superseded filter/search, or a load-more that
///   was in flight when the list was reset) is dropped instead of being
///   emitted or appended.
/// * A new [loadFirstPage] is never ignored because another one is running —
///   the newest request wins, so the list always matches the latest filter.
/// * [fetchData] (load more) does nothing while a first page is loading.
/// * Nothing is emitted once the bloc is closed.
class PaginationHandler<T, B extends BlocBase<BaseState<T>>> {
  bool isLoadingMore = false;
  bool hasMoreData = true;
  int currentPage = 1;
  final int pageSize;
  List<T> items = [];
  final B bloc;
  final String? cacheKey;
  IPaginatedCache<T>? _cacheOverride;

  int _generation = 0;
  bool _firstPageLoading = false;

  PaginationHandler({
    required this.bloc,
    this.cacheKey,
    this.pageSize = 15,
    IPaginatedCache<T>? cache,
  }) : _cacheOverride = cache;

  IPaginatedCache<T> get _cache =>
      _cacheOverride ??= getIt<IPaginatedCache<T>>();

  void _emit(BaseState<T> state) {
    if (bloc.isClosed) return;
    // The handler is a helper owned by the bloc; it emits on its behalf.
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    bloc.emit(state);
  }

  bool _isStale(int generation) => generation != _generation || bloc.isClosed;

  /// Removes items locally (e.g. after a successful delete) so a later
  /// load-more does not bring them back (API-011).
  void removeWhere(bool Function(T item) test) {
    items.removeWhere(test);
    _emit(bloc.state.copyWith(items: List<T>.from(items)));
  }

  Future<void> loadFirstPage(
    PaginateFunc<T> fetchFunction, {
    Map<String, dynamic>? params,
    String? cacheKey,
  }) async {
    final generation = ++_generation;
    _firstPageLoading = true;
    _emit(bloc.state.copyWith(status: Status.loading, items: []));
    items.clear();
    currentPage = 1;
    isLoadingMore = false;
    hasMoreData = true;

    try {
      final result = await fetchFunction(currentPage, pageSize, params);
      if (_isStale(generation)) return;
      await result.fold(
        (failure) async {
          if (cacheKey != null) {
            try {
              final cached = await _cache.getCachedPage(cacheKey: cacheKey);
              if (_isStale(generation)) return;
              if (cached.isNotEmpty) {
                items = List<T>.from(cached);
                _emit(
                  bloc.state.copyWith(
                    status: Status.success,
                    clearError: true,
                    items: List<T>.from(items),
                  ),
                );
                return;
              }
            } catch (e) {
              logger('Paginated cache fallback failed: $e');
            }
          }
          _emit(
            bloc.state.copyWith(
              status: Status.failure,
              errorMessage: failure.message,
            ),
          );
        },
        (data) async {
          items.addAll(data);
          if (cacheKey != null) {
            try {
              await _cache.cachePage(items, cacheKey: cacheKey);
            } catch (e) {
              logger('Paginated cache write failed: $e');
            }
            if (_isStale(generation)) return;
          }
          if (data.length >= pageSize) {
            currentPage++;
          } else {
            hasMoreData = false;
          }
          _emit(
            bloc.state.copyWith(
              status: Status.success,
              clearError: true,
              items: List<T>.from(items),
            ),
          );
        },
      );
    } finally {
      if (generation == _generation) _firstPageLoading = false;
    }
  }

  Future<void> fetchData(
    PaginateFunc<T> fetchFunction, {
    Map<String, dynamic>? params,
  }) async {
    if (!hasMoreData || isLoadingMore || _firstPageLoading) {
      logger(
        'Not loading more - hasMoreData: $hasMoreData, '
        'isLoadingMore: $isLoadingMore, firstPageLoading: $_firstPageLoading',
      );
      return;
    }

    final generation = _generation;
    isLoadingMore = true;
    if (currentPage > 1) {
      _emit(bloc.state.copyWith(status: Status.isLoadingMore));
    }

    final result = await fetchFunction(
      currentPage,
      pageSize,
      params?..removeWhere((key, value) => value == null || value == ''),
    );
    if (_isStale(generation)) {
      // The list was reset (new filter / refresh) while this page loaded.
      if (generation == _generation) isLoadingMore = false;
      return;
    }
    await result.fold(
      (failure) async {
        isLoadingMore = false;
        _emit(
          bloc.state.copyWith(
            status: Status.failure,
            errorMessage: failure.message,
          ),
        );
      },
      (data) async {
        items.addAll(data);
        if (data.length >= pageSize) {
          currentPage++;
        } else {
          hasMoreData = false;
        }
        isLoadingMore = false;
        _emit(
          bloc.state.copyWith(
            status: Status.success,
            clearError: true,
            items: List<T>.from(items),
          ),
        );
      },
    );
  }
}

typedef PaginateFunc<T> =
    Future<Either<Failure, List<T>>> Function(
      int page,
      int limit, [
      Map<String, dynamic>? params,
    ]);
