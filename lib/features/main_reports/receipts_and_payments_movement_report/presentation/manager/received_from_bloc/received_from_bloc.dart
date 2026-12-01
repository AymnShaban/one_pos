import '../../../receipts_and_payments_movement_report_import.dart';

class ReceivedFromBloc extends Bloc<ReceivedFromEvent, ReceivedFromState> {
  final ReportsLookupDataSource dataSource;

  ReceivedFromBloc({required this.dataSource})
    : super(const ReceivedFromState()) {
    on<LoadReceivedFrom>(_onLoadReceivedFrom);
    on<SelectReceivedFrom>(_onSelectReceivedFrom);
  }

  Future<void> _onLoadReceivedFrom(
    LoadReceivedFrom event,
    Emitter<ReceivedFromState> emit,
  ) async {
    emit(state.loading());

    final result = await dataSource.getReceivedFrom(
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

  void _onSelectReceivedFrom(
    SelectReceivedFrom event,
    Emitter<ReceivedFromState> emit,
  ) {
    final name = event.name;

    final exists = state.items.any((e) => e.name == name);

    if (exists) {
      emit(state.copyWith(selected: name, selection: {name}));
    }
  }
}
