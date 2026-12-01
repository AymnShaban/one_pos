import '../../../../invoice_profit_imports.dart';

class PayWaysBloc extends Bloc<PayWaysEvent, PayWaysState> {
  final ReportsLookupDataSource dataSource;

  PayWaysBloc({required this.dataSource}) : super(const PayWaysState()) {
    on<LoadPayWays>(_onLoad);
    on<SelectPayWay>(_onSelect);
  }

  Future<void> _onLoad(LoadPayWays event, Emitter<PayWaysState> emit) async {
    emit(state.loading());
    final result = await dataSource.getPayWays(
      forceRefresh: event.forceRefresh,
    );
    result.fold(
      (failure) => emit(state.failed(failure)),
      (items) => emit(state.loaded(items, keepSelection: true)),
    );
  }

  void _onSelect(SelectPayWay event, Emitter<PayWaysState> emit) {
    final key = event.payWayId;
    if (state.items.any((item) => item.pwid == key)) {
      emit(state.select(key));
    }
  }
}
