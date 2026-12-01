part of '../../../sales_imports.dart';

class SalesBloc extends Bloc<SalesEvent, BaseState<ItemModel>> {
  final SalesDataSource _dataSource;
  late final PaginationHandler<ItemModel, SalesBloc> _paginationHandler;

  int? _selectedCategoryId;
  int? _selectedPatternId;

  static const Duration productCacheTtl = Duration(minutes: 3);
  static const int productCacheEntries = 8;
  static const String staleSinceKey = 'stale_since';

  DateTime? _staleSince;

  final DateTime Function() _clock;
  final Map<String, (DateTime, List<ItemModel>)> _productCache = {};

  SalesBloc({required SalesDataSource dataSource, DateTime Function()? clock})
    : _dataSource = dataSource,
      _clock = clock ?? DateTime.now,
      super(const BaseState()) {
    _paginationHandler = PaginationHandler(bloc: this);
    on<FilterByCategory>(_onFilterByCategory);
    on<LoadMoreProducts>(_onLoadMore);
    on<ReloadProducts>(_onReloadProducts);
    on<RetryProducts>((e, emit) => _isReady ? _reloadFirstPage(emit) : null);
    on<SetActivePattern>(_onSetActivePattern);
  }

  bool get _isReady =>
      (_selectedCategoryId ?? 0) > 0 && (_selectedPatternId ?? 0) > 0;

  Future<void> _reloadFirstPage(
    Emitter<BaseState<ItemModel>> emit, {
    bool force = false,
  }) async {
    final patternId = _selectedPatternId ?? 0;
    final groupId = _selectedCategoryId ?? 0;
    _staleSince = null;
    await _paginationHandler.loadFirstPage(
      (page, limit, [params]) =>
          _cachedProducts(page, limit, patternId, groupId, force: force),
    );
    final stale = _staleSince;
    final marked = state.metadata[staleSinceKey];
    if (isClosed || marked == stale) return;
    emit(
      state.copyWith(
        metadata: stale == null ? const {} : {staleSinceKey: stale},
      ),
    );
  }

  Future<Either<Failure, List<ItemModel>>> _cachedProducts(
    int page,
    int limit,
    int patternId,
    int groupId, {
    required bool force,
  }) async {
    final key = '$patternId:$groupId';
    final hit = _productCache[key];
    if (!force &&
        hit != null &&
        _clock().difference(hit.$1) < productCacheTtl) {
      return Right(hit.$2);
    }
    final result = await _dataSource.getProducts(
      page: page,
      limit: limit,
      patternId: patternId,
      groupId: groupId,
    );
    return result.fold(
      (failure) {
        if (hit == null) return result;
        _staleSince = hit.$1;
        return Right(hit.$2);
      },
      (items) {
        _productCache.remove(key);
        if (_productCache.length >= productCacheEntries) {
          _productCache.remove(_productCache.keys.first);
        }
        _productCache[key] = (_clock(), items);
        return result;
      },
    );
  }

  Future<void> _onReloadProducts(
    ReloadProducts event,
    Emitter<BaseState<ItemModel>> emit,
  ) async {
    _productCache.clear();
    if (!_isReady) return;
    await _reloadFirstPage(emit, force: true);
  }

  Future<void> _onFilterByCategory(
    FilterByCategory event,
    Emitter<BaseState<ItemModel>> emit,
  ) async {
    _selectedCategoryId = event.categoryId;
    if (!_isReady) return;
    await _reloadFirstPage(emit);
  }

  Future<void> _onSetActivePattern(
    SetActivePattern event,
    Emitter<BaseState<ItemModel>> emit,
  ) async {
    _selectedPatternId = event.patternId;
    if (!_isReady) return;
    await _reloadFirstPage(emit);
  }

  Future<void> _onLoadMore(
    LoadMoreProducts event,
    Emitter<BaseState<ItemModel>> emit,
  ) async {
    if (!_isReady) return;
    if (!SalesDataSourceImpl.isServerPaginated) return;
    await _paginationHandler.fetchData(
      (page, limit, [params]) => _dataSource.getProducts(
        page: page,
        limit: limit,
        patternId: _selectedPatternId ?? 0,
        groupId: _selectedCategoryId ?? 0,
      ),
    );
  }
}
