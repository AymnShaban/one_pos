part of '../../../sales_imports.dart';

class ProductSearchBloc extends Bloc<ProductSearchEvent, BaseState<ItemModel>> {
  final ProductSearchDataSource _dataSource;
  final int patternId;
  late final PaginationHandler<ItemModel, ProductSearchBloc> _paginationHandler;
  String _query = '';

  ProductSearchBloc({
    required ProductSearchDataSource dataSource,
    required this.patternId,
  }) : _dataSource = dataSource,
       super(const BaseState()) {
    _paginationHandler = PaginationHandler(bloc: this);
    on<SearchProducts>(_onSearch);
    on<LoadMoreSearchResults>(_onLoadMore);
  }

  Future<void> _onSearch(
    SearchProducts event,
    Emitter<BaseState<ItemModel>> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) {
      _query = '';
      _paginationHandler.invalidate();
      emit(const BaseState<ItemModel>(status: Status.success, items: []));
      return;
    }
    if (query == _query &&
        (state.status == Status.loading ||
            state.status == Status.success ||
            state.status == Status.isLoadingMore)) {
      return;
    }
    _query = query;
    await _paginationHandler.loadFirstPage(
      (page, limit, [params]) => _dataSource.searchProducts(
        page: page,
        limit: limit,
        patternId: patternId,
        search: _query,
      ),
    );
  }

  Future<void> _onLoadMore(
    LoadMoreSearchResults event,
    Emitter<BaseState<ItemModel>> emit,
  ) async {
    if (_query.isEmpty) return;
    await _paginationHandler.fetchData(
      (page, limit, [params]) => _dataSource.searchProducts(
        page: page,
        limit: limit,
        patternId: patternId,
        search: _query,
      ),
    );
  }
}
