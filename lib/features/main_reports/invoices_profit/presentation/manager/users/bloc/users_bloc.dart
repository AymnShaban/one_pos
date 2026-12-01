import '../../../../invoice_profit_imports.dart';

class UsersBloc extends Bloc<UsersEvent, UsersState> {
  final ReportsLookupDataSource dataSource;

  UsersBloc({required this.dataSource}) : super(const UsersState()) {
    on<LoadUsers>(_onLoad);
    on<SelectUser>(_onSelect);
  }

  Future<void> _onLoad(LoadUsers event, Emitter<UsersState> emit) async {
    emit(state.loading());
    final result = await dataSource.getUsers(forceRefresh: event.forceRefresh);
    result.fold(
      (failure) => emit(state.failed(failure)),
      (items) => emit(state.loaded(items, keepSelection: true)),
    );
  }

  void _onSelect(SelectUser event, Emitter<UsersState> emit) {
    final key = event.userName;
    if (state.items.any((item) => item.fullUserName == key)) {
      emit(state.select(key));
    }
  }
}
