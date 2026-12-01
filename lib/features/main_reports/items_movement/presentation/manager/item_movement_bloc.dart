import '../../items_movement_import.dart';
import '../../../../../core/bloc/event_transformers.dart';

class ItemMovementBloc
    extends Bloc<ItemMovementEvent, BaseState<ItemMovementResponseModel>> {
  final MainReportsDataSource dataSource;

  ItemMovementBloc({required this.dataSource})
    : super(const BaseState<ItemMovementResponseModel>()) {
    on<LoadItemMovementReport>(
      _onLoadItemMovementReport,
      transformer: restartable(),
    );

    on<ClearItemMovementReport>(_onClearItemMovementReport);
  }

  Future<void> _onLoadItemMovementReport(
    LoadItemMovementReport event,
    Emitter<BaseState<ItemMovementResponseModel>> emit,
  ) async {
    emit(state.copyWith(status: Status.loading, clearError: true));

    final result = await dataSource.getItemMovementReport(event.request);

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: Status.failure,
            errorMessage: failure.message,
            failure: failure,
          ),
        );
      },
      (report) {
        emit(
          state.copyWith(
            status: Status.success,
            data: report,
            clearError: true,
          ),
        );
      },
    );
  }

  void _onClearItemMovementReport(
    ClearItemMovementReport event,
    Emitter<BaseState<ItemMovementResponseModel>> emit,
  ) {
    emit(const BaseState<ItemMovementResponseModel>(status: Status.initial));
  }
}
