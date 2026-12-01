import '../../../shared_imports.dart';

class CurrenciesBloc extends Bloc<CurrenciesEvent, CurrenciesState> {
  final ReportsLookupDataSource dataSource;

  CurrenciesBloc({required this.dataSource}) : super(const CurrenciesState()) {
    on<LoadCurrencies>(_onLoadCurrencies);
    on<SelectCurrency>(_onSelectCurrency);
  }

  Future<void> _onLoadCurrencies(
    LoadCurrencies event,
    Emitter<CurrenciesState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading, clearError: true));

    final result = await dataSource.getCurrencies(
      forceRefresh: event.forceRefresh,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(status: Status.failure, errorMessage: failure.message),
      ),
      (currencies) {
        int? selectedId;
        double? selectedRate;

        if (currencies.isNotEmpty) {
          final defaultCurrency = currencies.firstWhere(
            (c) => c.rate == 1.0,
            orElse: () => currencies.first,
          );
          selectedId = defaultCurrency.currencyID;
          selectedRate = defaultCurrency.rate;
        }

        final allIds = currencies.map((c) => c.currencyID).toSet();

        emit(
          state.copyWith(
            status: Status.success,
            currencies: currencies,
            selectedCurrencyId: selectedId,
            selectedCurrencyIds: allIds,
            selectedExchangeRate: selectedRate,
            clearError: true,
          ),
        );
      },
    );
  }

  void _onSelectCurrency(SelectCurrency event, Emitter<CurrenciesState> emit) {
    final currencyId = event.currencyId;

    final exists = state.currencies.any((c) => c.currencyID == currencyId);

    if (exists) {
      final selectedCurrency = state.currencies.firstWhere(
        (c) => c.currencyID == currencyId,
      );

      emit(
        state.copyWith(
          selectedCurrencyId: currencyId,
          selectedCurrencyIds: {currencyId},
          selectedExchangeRate: selectedCurrency.rate,
        ),
      );
    }
  }
}
