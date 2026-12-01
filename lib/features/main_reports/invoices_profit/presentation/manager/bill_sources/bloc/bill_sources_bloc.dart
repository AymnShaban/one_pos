import '../../../../invoice_profit_imports.dart';

class BillSourcesBloc extends Bloc<BillSourcesEvent, BillSourcesState> {
  final ReportsLookupDataSource dataSource;

  BillSourcesBloc({required this.dataSource})
    : super(const BillSourcesState()) {
    on<LoadBillSources>(_onLoad);
    on<SelectBillSource>(_onSelect);
  }

  static const int allSourcesCode = 0;

  Future<void> _onLoad(
    LoadBillSources event,
    Emitter<BillSourcesState> emit,
  ) async {
    emit(state.loading());
    final result = await dataSource.getBillSources(
      forceRefresh: event.forceRefresh,
    );
    result.fold(
      (failure) => emit(state.failed(failure)),
      (billSources) => emit(
        state.loaded(
          [
            const BillSourceModel(
              code: allSourcesCode,
              arName: "الكل",
              latinName: "All",
            ),
            ...billSources,
          ],
          selected: allSourcesCode,
          allSelected: true,
        ),
      ),
    );
  }

  void _onSelect(SelectBillSource event, Emitter<BillSourcesState> emit) {
    emit(
      state.copyWith(
        selected: event.billSourceId,
        allSelected: event.billSourceId == allSourcesCode,
      ),
    );
  }
}
