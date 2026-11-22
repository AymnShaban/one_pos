import '../../../../invoice_profit_imports.dart';

class CustomersBloc extends Bloc<CustomersEvent, CustomersState> {
  final ReportsLookupDataSource dataSource;

  CustomersBloc({required this.dataSource}) : super(const CustomersState()) {
    on<LoadCustomers>(_onLoadCustomers);
    on<SelectCustomer>(_onSelectCustomer);
  }

  /// API-008: id of the latest search. Each keystroke starts a search; an
  /// older response arriving last must not replace the newer results.
  int _searchRequest = 0;

  Future<void> _onLoadCustomers(
    LoadCustomers event,
    Emitter<CustomersState> emit,
  ) async {
    final request = ++_searchRequest;
    emit(state.copyWith(status: Status.loading));

    final result = await dataSource.getCustomers(search: event.search);
    if (request != _searchRequest) return;

    result.fold(
      (failure) => emit(
        state.copyWith(status: Status.failure, errorMessage: failure.message),
      ),
      (customers) {
        // ✅ منغير تحديد قيمة افتراضية
        emit(
          state.copyWith(
            status: Status.success,
            customers: customers,
            // ❌ مش بنحدد selectedCustomerId
            selectedCustomerId: null,
            clearError: true, // API-017: `errorMessage: null` was a no-op
          ),
        );
      },
    );
  }

  void _onSelectCustomer(SelectCustomer event, Emitter<CustomersState> emit) {
    emit(state.copyWith(selectedCustomerId: event.customerId));
  }
}
