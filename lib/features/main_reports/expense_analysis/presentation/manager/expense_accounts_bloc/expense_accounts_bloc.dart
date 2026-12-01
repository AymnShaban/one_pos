import '../../../expense_analysis_imports.dart';

class ExpenseAccountsBloc
    extends Bloc<ExpenseAccountsEvent, ExpenseAccountsState> {
  final ReportsLookupDataSource dataSource;

  ExpenseAccountsBloc({required this.dataSource})
    : super(const ExpenseAccountsState()) {
    on<LoadExpenseAccounts>(_onLoadExpenseAccounts);
    on<SelectExpenseAccount>(_onSelectExpenseAccount);
    on<ClearExpenseAccounts>(_onClearExpenseAccounts);
  }

  Future<void> _onLoadExpenseAccounts(
    LoadExpenseAccounts event,
    Emitter<ExpenseAccountsState> emit,
  ) async {
    emit(state.loading());

    final result = await dataSource.getExpenseAccounts(search: event.search);

    result.fold(
      (failure) => emit(
        state.copyWith(status: Status.failure, errorMessage: failure.message),
      ),
      (accounts) {
        final selectedId = accounts.isNotEmpty ? accounts.first.id : null;
        emit(
          state.copyWith(
            status: Status.success,
            items: accounts,
            selected: selectedId,
            clearError: true,
          ),
        );
      },
    );
  }

  void _onSelectExpenseAccount(
    SelectExpenseAccount event,
    Emitter<ExpenseAccountsState> emit,
  ) {
    emit(state.copyWith(selected: event.accountId));
  }

  void _onClearExpenseAccounts(
    ClearExpenseAccounts event,
    Emitter<ExpenseAccountsState> emit,
  ) {
    emit(
      state.copyWith(
        status: Status.initial,
        items: [],
        clearSelection: true,
        clearError: true,
      ),
    );
  }
}
