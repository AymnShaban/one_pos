import '../../../receipts_and_payments_movement_report_import.dart';
import '../../../../../../core/bloc/event_transformers.dart';

class VouchersBloc extends Bloc<VouchersEvent, VouchersState> {
  final MainReportsDataSource dataSource;

  VouchersBloc({required this.dataSource}) : super(const VouchersState()) {
    on<LoadVouchersReport>(_onLoadVouchersReport, transformer: restartable());
    on<ClearVouchersReport>(_onClearVouchersReport);
  }

  Future<void> _onLoadVouchersReport(
    LoadVouchersReport event,
    Emitter<VouchersState> emit,
  ) async {
    emit(
      state.copyWith(status: Status.loading, clearError: true, clearData: true),
    );

    final result = await dataSource.getVouchersReport(event.request);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          errorMessage: failure.message,
          failure: failure,
        ),
      ),
      (data) => emit(
        state.copyWith(status: Status.success, data: data, clearError: true),
      ),
    );
  }

  void _onClearVouchersReport(
    ClearVouchersReport event,
    Emitter<VouchersState> emit,
  ) {
    emit(const VouchersState(status: Status.initial));
  }
}
