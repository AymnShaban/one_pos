import '../../item_profit_import.dart';
import '../../../../../core/bloc/event_transformers.dart';

class ItemProfitBloc
    extends Bloc<ItemProfitEvent, BaseState<ItemProfitResponseModel>> {
  final MainReportsDataSource dataSource;

  ItemProfitBloc({required this.dataSource})
    : super(const BaseState<ItemProfitResponseModel>()) {
    on<LoadItemProfitReport>(
      _onLoadItemProfitReport,
      transformer: restartable(),
    );
    on<ClearItemProfitReport>(_onClearItemProfitReport);
  }

  Future<void> _onLoadItemProfitReport(
    LoadItemProfitReport event,
    Emitter<BaseState<ItemProfitResponseModel>> emit,
  ) async {
    emit(
      state.copyWith(status: Status.loading, clearError: true, clearData: true),
    );

    final result = await dataSource.getItemProfitReport(event.request);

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

  void _onClearItemProfitReport(
    ClearItemProfitReport event,
    Emitter<BaseState<ItemProfitResponseModel>> emit,
  ) {
    emit(const BaseState<ItemProfitResponseModel>(status: Status.initial));
  }
}
