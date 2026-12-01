import '../../item_movement_balance_import.dart';
import '../../../../../core/bloc/event_transformers.dart';

class ItemMovementBalanceBloc
    extends
        Bloc<
          ItemMovementBalanceEvent,
          BaseState<ItemMovementBalanceResponseModel>
        > {
  final MainReportsDataSource dataSource;

  ItemMovementBalanceBloc({required this.dataSource})
    : super(const BaseState<ItemMovementBalanceResponseModel>()) {
    on<LoadItemMovementBalanceReport>(
      _onLoadItemMovementBalanceReport,
      transformer: restartable(),
    );
    on<ClearItemMovementBalanceReport>(_onClearItemMovementBalanceReport);
  }

  Future<void> _onLoadItemMovementBalanceReport(
    LoadItemMovementBalanceReport event,
    Emitter<BaseState<ItemMovementBalanceResponseModel>> emit,
  ) async {
    emit(
      state.copyWith(status: Status.loading, clearError: true, clearData: true),
    );

    final result = await dataSource.getItemMovementBalanceReport(event.request);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          errorMessage: failure.message,
          failure: failure,
        ),
      ),
      (report) => emit(
        state.copyWith(status: Status.success, data: report, clearError: true),
      ),
    );
  }

  void _onClearItemMovementBalanceReport(
    ClearItemMovementBalanceReport event,
    Emitter<BaseState<ItemMovementBalanceResponseModel>> emit,
  ) {
    emit(
      const BaseState<ItemMovementBalanceResponseModel>(status: Status.initial),
    );
  }
}
