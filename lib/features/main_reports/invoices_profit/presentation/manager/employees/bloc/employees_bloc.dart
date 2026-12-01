import '../../../../invoice_profit_imports.dart';

class EmployeesBloc extends Bloc<EmployeesEvent, EmployeesState> {
  final ReportsLookupDataSource dataSource;

  EmployeesBloc({required this.dataSource}) : super(const EmployeesState()) {
    on<LoadEmployees>(_onLoad);
    on<SelectEmployee>(_onSelect);
  }

  Future<void> _onLoad(
    LoadEmployees event,
    Emitter<EmployeesState> emit,
  ) async {
    emit(state.loading());
    final result = await dataSource.getEmployees(
      searchText: event.searchText,
      forceRefresh: event.forceRefresh,
    );
    result.fold(
      (failure) => emit(state.failed(failure)),
      (employees) => emit(state.loaded(employees, keepSelection: true)),
    );
  }

  void _onSelect(SelectEmployee event, Emitter<EmployeesState> emit) {
    final key = event.employeeId;
    if (state.items.any((e) => e.empId == key)) {
      emit(state.select(key));
    }
  }
}
