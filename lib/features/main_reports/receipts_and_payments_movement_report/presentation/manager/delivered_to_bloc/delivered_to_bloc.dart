import '../../../receipts_and_payments_movement_report_import.dart';

class DeliveredToBloc extends Bloc<DeliveredToEvent, DeliveredToState> {
  final ReportsLookupDataSource dataSource;

  DeliveredToBloc({required this.dataSource})
    : super(const DeliveredToState()) {
    on<LoadDeliveredTo>(_onLoadDeliveredTo);
    on<SelectDeliveredTo>(_onSelectDeliveredTo);
  }

  Future<void> _onLoadDeliveredTo(
    LoadDeliveredTo event,
    Emitter<DeliveredToState> emit,
  ) async {
    emit(state.loading());

    final result = await dataSource.getDeliveredTo(
      search: event.search,
      forceRefresh: event.forceRefresh,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(status: Status.failure, errorMessage: failure.message),
      ),
      (items) {
        emit(
          state.copyWith(
            status: Status.success,
            items: items,
            selected: null,
            selection: const {},
            clearError: true,
          ),
        );
      },
    );
  }

  void _onSelectDeliveredTo(
    SelectDeliveredTo event,
    Emitter<DeliveredToState> emit,
  ) {
    final name = event.name;

    final exists = state.items.any((e) => e.name == name);

    if (exists) {
      emit(state.copyWith(selected: name, selection: {name}));
    }
  }
}
