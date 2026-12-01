import '../../../../invoice_profit_imports.dart';
import '../../../../../../../core/bloc/event_transformers.dart';

class CustomersBloc extends Bloc<CustomersEvent, CustomersState> {
  final ReportsLookupDataSource dataSource;

  CustomersBloc({required this.dataSource}) : super(const CustomersState()) {
    on<LoadCustomers>(
      _onLoad,
      transformer: debounceRestartable(const Duration(milliseconds: 300)),
    );
    on<SelectCustomer>(_onSelect);
  }

  int _searchRequest = 0;

  Future<void> _onLoad(
    LoadCustomers event,
    Emitter<CustomersState> emit,
  ) async {
    final request = ++_searchRequest;
    emit(state.loading());
    final result = await dataSource.getCustomers(
      search: event.search,
      forceRefresh: event.forceRefresh,
    );
    if (request != _searchRequest) return;
    result.fold(
      (failure) => emit(state.failed(failure)),
      (customers) => emit(state.loaded(customers, keepSelection: true)),
    );
  }

  void _onSelect(SelectCustomer event, Emitter<CustomersState> emit) {
    emit(state.copyWith(selected: event.customerId));
  }
}
