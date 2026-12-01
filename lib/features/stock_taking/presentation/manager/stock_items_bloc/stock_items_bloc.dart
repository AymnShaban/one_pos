import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/pagination_helper.dart';
import '../../../../../core/bloc/paginated_bloc/paginated_bloc.dart';
import '../../../../../core/errors/either.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/models/item_model.dart';
import '../../../../new_invoice/new_invoice_imports.dart';
import 'stock_items_event.dart';

export 'stock_items_event.dart';

class StockItemsBloc extends Bloc<StockItemsEvent, BaseState<ItemModel>> {
  static const int pageSize = 20;
  static const int allPatterns = 0;

  final ProductSearchDataSource _dataSource;
  late final PaginationHandler<ItemModel, StockItemsBloc> _pagination;

  StockItemsBloc(this._dataSource) : super(const BaseState()) {
    _pagination = PaginationHandler(
      bloc: this,
      pageSize: pageSize,
      keyOf: (item) => (item.productId, item.barCode),
    );
    on<StockItemsRequested>(_onRequested);
    on<StockItemsNextPageRequested>(_onNextPageRequested);
  }

  bool get hasMore => _pagination.hasMoreData;

  Future<Either<Failure, List<ItemModel>>> _fetch(
    int page,
    int limit, [
    Map<String, dynamic>? _,
  ]) => _dataSource.searchProducts(
    page: page,
    limit: limit,
    patternId: allPatterns,
    search: '',
  );

  Future<void> _onRequested(
    StockItemsRequested event,
    Emitter<BaseState<ItemModel>> emit,
  ) async {
    if (state.isLoading || state.items.isNotEmpty) return;
    await _pagination.loadFirstPage(_fetch);
  }

  Future<void> _onNextPageRequested(
    StockItemsNextPageRequested event,
    Emitter<BaseState<ItemModel>> emit,
  ) async {
    if (state.items.isEmpty) return;
    if (state.hasLoadMoreError && !event.retry) return;
    await _pagination.fetchData(_fetch);
  }
}
