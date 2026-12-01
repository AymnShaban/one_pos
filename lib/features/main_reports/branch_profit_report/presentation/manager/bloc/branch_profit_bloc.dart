import '../../../branch_profit_import.dart';
import '../../../../../../core/bloc/event_transformers.dart';

class BranchProfitBloc
    extends Bloc<BranchProfitEvent, BaseState<BranchProfitResponseModel>> {
  final MainReportsDataSource dataSource;

  BranchProfitBloc({required this.dataSource})
    : super(const BaseState<BranchProfitResponseModel>()) {
    on<LoadBranchProfitReport>(
      _onLoadBranchProfitReport,
      transformer: restartable(),
    );
    on<ClearBranchProfitReport>(_onClearBranchProfitReport);
  }

  Future<void> _onLoadBranchProfitReport(
    LoadBranchProfitReport event,
    Emitter<BaseState<BranchProfitResponseModel>> emit,
  ) async {
    emit(
      state.copyWith(status: Status.loading, clearError: true, clearData: true),
    );

    final result = await dataSource.getBranchProfitReport(event.request);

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

  void _onClearBranchProfitReport(
    ClearBranchProfitReport event,
    Emitter<BaseState<BranchProfitResponseModel>> emit,
  ) {
    emit(const BaseState<BranchProfitResponseModel>(status: Status.initial));
  }
}
