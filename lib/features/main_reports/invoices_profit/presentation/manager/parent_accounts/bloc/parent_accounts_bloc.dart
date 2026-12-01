import '../../../../invoice_profit_imports.dart';

class ParentAccountsBloc
    extends Bloc<ParentAccountsEvent, ParentAccountsState> {
  final ReportsLookupDataSource dataSource;

  ParentAccountsBloc({required this.dataSource})
    : super(const ParentAccountsState()) {
    on<LoadParentAccounts>(_onLoad);
    on<SelectParentAccount>(_onSelect);
  }

  Future<void> _onLoad(
    LoadParentAccounts event,
    Emitter<ParentAccountsState> emit,
  ) async {
    emit(state.loading());
    final result = await dataSource.getParentAccounts(
      forceRefresh: event.forceRefresh,
    );
    result.fold(
      (failure) => emit(state.failed(failure)),
      (items) => emit(state.loaded(items, keepSelection: true)),
    );
  }

  void _onSelect(SelectParentAccount event, Emitter<ParentAccountsState> emit) {
    final key = event.parentAccountId;
    if (state.items.any((item) => item.acID == key)) {
      emit(state.select(key));
    }
  }
}
