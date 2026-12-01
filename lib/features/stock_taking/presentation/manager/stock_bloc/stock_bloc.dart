import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/paginated_bloc.dart';
import '../../../data/datasources/stock_datasource.dart';
import '../../../data/models/add_stock_items_response.dart';
import 'stock_event.dart';
import 'stock_state.dart';

export 'stock_event.dart';
export 'stock_state.dart';

class StockBloc extends Bloc<StockEvent, StockState> {
  final StockDataSource _dataSource;

  StockBloc(this._dataSource) : super(const StockState()) {
    on<StockStoresRequested>(_onStoresRequested);
    on<StockItemsSubmitted>(_onItemsSubmitted);
    on<StockAddStateReset>(_onAddStateReset);
  }

  Future<void> _onStoresRequested(
    StockStoresRequested event,
    Emitter<StockState> emit,
  ) async {
    emit(
      state.copyWith(
        storesState: state.storesState.copyWith(
          status: Status.loading,
          failure: null,
          errorMessage: null,
        ),
      ),
    );

    final result = await _dataSource.getStores();

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            storesState: state.storesState.copyWith(
              status: Status.failure,
              failure: failure,
              errorMessage: failure.message,
            ),
          ),
        );
      },
      (stores) {
        emit(
          state.copyWith(
            storesState: state.storesState.copyWith(
              status: Status.success,
              data: stores,
              failure: null,
              errorMessage: null,
              lastUpdated: DateTime.now(),
            ),
          ),
        );
      },
    );
  }

  Future<void> _onItemsSubmitted(
    StockItemsSubmitted event,
    Emitter<StockState> emit,
  ) async {
    emit(
      state.copyWith(
        addStockState: state.addStockState.copyWith(
          status: Status.loading,
          failure: null,
          errorMessage: null,
        ),
      ),
    );

    final result = await _dataSource.addStockItems(event.request);

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            addStockState: state.addStockState.copyWith(
              status: Status.failure,
              failure: failure,
              errorMessage: failure.message,
            ),
          ),
        );
      },
      (response) {
        if (!response.success) {
          emit(
            state.copyWith(
              addStockState: state.addStockState.copyWith(
                status: Status.failure,
                data: response,
                errorMessage: response.message,
              ),
            ),
          );
          return;
        }

        emit(
          state.copyWith(
            addStockState: state.addStockState.copyWith(
              status: Status.success,
              data: response,
              failure: null,
              errorMessage: null,
              lastUpdated: DateTime.now(),
            ),
          ),
        );
      },
    );
  }

  void _onAddStateReset(StockAddStateReset event, Emitter<StockState> emit) {
    emit(
      state.copyWith(addStockState: const BaseState<AddStockItemsResponse>()),
    );
  }
}
