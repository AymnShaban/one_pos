import '../di/services_imports.dart';
import '../utils/helper.dart';

class PaginationHandler<T, B extends BlocBase<BaseState<T>>> {
  bool isLoadingMore = false;
  bool hasMoreData = true;
  int currentPage = 1;
  final int pageSize;
  List<T> items = [];
  final B bloc;
  final String? cacheKey;
  final Object? Function(T item)? keyOf;
  IPaginatedCache<T>? _cacheOverride;

  int _generation = 0;
  bool _firstPageLoading = false;

  PaginationHandler({
    required this.bloc,
    this.cacheKey,
    this.pageSize = 15,
    this.keyOf,
    IPaginatedCache<T>? cache,
  }) : _cacheOverride = cache;

  IPaginatedCache<T> get _cache =>
      _cacheOverride ??= getIt<IPaginatedCache<T>>();

  void _emit(BaseState<T> state) {
    if (bloc.isClosed) return;
    final Emittable<BaseState<T>> target = bloc;
    target.emit(state);
  }

  bool _isStale(int generation) => generation != _generation || bloc.isClosed;

  void invalidate() {
    _generation++;
    _firstPageLoading = false;
    isLoadingMore = false;
    hasMoreData = true;
    currentPage = 1;
    items.clear();
  }

  int _append(List<T> data) {
    final key = keyOf;
    if (key == null) {
      items.addAll(data);
      return data.length;
    }
    final seen = items.map(key).toSet();
    final fresh = data.where((item) => seen.add(key(item))).toList();
    items.addAll(fresh);
    return fresh.length;
  }

  void _advance(List<T> data, int added) {
    if (data.length >= pageSize && (keyOf == null || added > 0)) {
      currentPage++;
    } else {
      hasMoreData = false;
    }
  }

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
          final added = _append(data);
          if (cacheKey != null) {
            try {
              await _cache.cachePage(items, cacheKey: cacheKey);
            } catch (e) {
              logger('Paginated cache write failed: $e');
            }
            if (_isStale(generation)) return;
          }
          _advance(data, added);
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
      params == null
          ? null
          : (Map<String, dynamic>.of(params)
              ..removeWhere((key, value) => value == null || value == '')),
    );
    if (_isStale(generation)) {
      if (generation == _generation) isLoadingMore = false;
      return;
    }
    await result.fold(
      (failure) async {
        isLoadingMore = false;
        _emit(
          bloc.state.copyWith(
            status: items.isEmpty ? Status.failure : Status.success,
            errorMessage: failure.message,
            failure: failure,
            items: List<T>.from(items),
          ),
        );
      },
      (data) async {
        _advance(data, _append(data));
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
