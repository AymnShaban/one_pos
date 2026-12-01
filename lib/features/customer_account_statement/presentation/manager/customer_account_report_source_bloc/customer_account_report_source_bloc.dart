import '../../../customer_account_imports.dart';

class CustomerAccountReportSourceBloc
    extends
        Bloc<
          CustomerAccountReportSourceEvent,
          CustomerAccountReportSourceState
        > {
  final CustomerAccountReportSourceDataSource dataSource;

  CustomerAccountReportSourceBloc({required this.dataSource})
    : super(const CustomerAccountReportSourceState()) {
    on<LoadCustomerAccountReportSources>(_onLoadReportSources);

    on<SelectCustomerAccountReportSource>(_onSelectReportSource);

    on<ClearCustomerAccountReportSources>(_onClearReportSources);

    on<SetCustomerAccountReportSources>(_onSetReportSources);
  }

  void _onSetReportSources(
    SetCustomerAccountReportSources event,
    Emitter<CustomerAccountReportSourceState> emit,
  ) {
    final selected = state.items
        .where((item) => event.values.contains(item.value))
        .map((item) => item.value)
        .toList();
    if (selected.isEmpty) {
      emit(state.copyWith(clearSelection: true));
      return;
    }
    emit(state.copyWith(selection: selected.toSet(), selected: selected.last));
  }

  Future<void> _onLoadReportSources(
    LoadCustomerAccountReportSources event,
    Emitter<CustomerAccountReportSourceState> emit,
  ) async {
    emit(state.loading());

    final result = await dataSource.load(forceRefresh: event.forceRefresh);

    result.fold(
      (failure) {
        emit(
          state.copyWith(status: Status.failure, errorMessage: failure.message),
        );
      },
      (items) {
        final selectedItems = items
            .where((item) => item.checked)
            .map((item) => item.value)
            .toSet();

        final selectedItem = selectedItems.isNotEmpty
            ? selectedItems.first
            : null;

        emit(
          state.copyWith(
            status: Status.success,
            items: items,
            selection: selectedItems,
            selected: selectedItem,
            clearError: true,
          ),
        );
      },
    );
  }

  void _onSelectReportSource(
    SelectCustomerAccountReportSource event,
    Emitter<CustomerAccountReportSourceState> emit,
  ) {
    final exists = state.items.any((item) => item.value == event.value);

    if (!exists) return;

    final selectedItems = {...state.selectedItems};

    if (selectedItems.contains(event.value)) {
      selectedItems.remove(event.value);
    } else {
      selectedItems.add(event.value);
    }

    emit(state.copyWith(selection: selectedItems, selected: event.value));
  }

  void _onClearReportSources(
    ClearCustomerAccountReportSources event,
    Emitter<CustomerAccountReportSourceState> emit,
  ) {
    emit(state.copyWith(clearSelection: true));
  }
}
