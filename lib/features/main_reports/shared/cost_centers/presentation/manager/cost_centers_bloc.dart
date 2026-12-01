import '../../../shared_imports.dart';

class CostCentersBloc extends Bloc<CostCentersEvent, CostCentersState> {
  final ReportsLookupDataSource dataSource;

  CostCentersBloc({required this.dataSource})
    : super(const CostCentersState()) {
    on<LoadCostCenters>(_onLoadCostCenters);
    on<SelectCostCenter>(_onSelectCostCenter);
  }

  Future<void> _onLoadCostCenters(
    LoadCostCenters event,
    Emitter<CostCentersState> emit,
  ) async {
    emit(state.loading());

    final result = await dataSource.getCostCenters(
      forceRefresh: event.forceRefresh,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(status: Status.failure, errorMessage: failure.message),
      ),
      (costCenters) {
        emit(
          state.copyWith(
            status: Status.success,
            items: costCenters,
            selected: null,
            selection: null,
            clearError: true,
          ),
        );
      },
    );
  }

  void _onSelectCostCenter(
    SelectCostCenter event,
    Emitter<CostCentersState> emit,
  ) {
    final costCenterId = event.costCenterId;

    final exists = state.costCenters.any((c) => c.coID == costCenterId);

    if (exists) {
      emit(state.copyWith(selected: costCenterId, selection: {costCenterId}));
    }
  }
}
