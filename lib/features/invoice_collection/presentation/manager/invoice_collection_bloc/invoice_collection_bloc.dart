part of '../../../invoice_collection_imports.dart';

class InvoiceCollectionBloc
    extends Bloc<InvoiceCollectionEvent, InvoiceCollectionState> {
  final InvoiceCollectionDataSource _dataSource;

  InvoiceCollectionBloc({required InvoiceCollectionDataSource dataSource})
    : _dataSource = dataSource,
      super(const InvoiceCollectionState()) {
    on<LoadCollectionSetupData>(_onLoadSetup);
    on<CollectionBranchChanged>(_onBranchChanged);
    on<CollectionCurrencyChanged>(_onCurrencyChanged);
    on<CollectionPayWayChanged>(_onPayWayChanged);
    on<CollectionBondTypeChanged>(_onBondTypeChanged);
    on<CollectionInvoiceLinked>(_onInvoiceLinked);
    on<CollectionCustomerSearched>(
      _onCustomerSearched,
      transformer: restartable(),
    );
    on<SubmitCollection>(_onSubmit);
    on<EditCollection>(_onEdit);
  }

  Future<void> _onLoadSetup(
    LoadCollectionSetupData event,
    Emitter<InvoiceCollectionState> emit,
  ) async {
    emit(
      state.copyWith(
        currenciesStatus: Status.loading,
        payWaysStatus: Status.loading,
        bondTypesStatus: Status.loading,
      ),
    );

    if (state.selectedBranchId != 0) {
      await _loadBondTypes(state.selectedBranchId, emit);
    }

    final currenciesResult = await _dataSource.getCurrencies();
    currenciesResult.fold(
      (failure) => emit(
        state.copyWith(
          currenciesStatus: Status.failure,
          errorMessage: failure.message,
        ),
      ),
      (currencies) {
        final kept = currencies
            .where((c) => c['CurrencyID'] == state.selectedCurrencyId)
            .firstOrNull;
        final chosen =
            kept ?? (currencies.isNotEmpty ? currencies.first : null);
        emit(
          state.copyWith(
            currenciesStatus: Status.success,
            currencies: currencies,
            selectedCurrencyId: (chosen?['CurrencyID'] as num?)?.toInt() ?? 0,
            selectedCurrencyRate: kept != null
                ? state.selectedCurrencyRate
                : ((chosen?['Rate'] as num?) ?? 1.0).toDouble(),
          ),
        );
      },
    );

    final payWaysResult = await _dataSource.getPayWays();
    payWaysResult.fold(
      (failure) => emit(
        state.copyWith(
          payWaysStatus: Status.failure,
          errorMessage: failure.message,
        ),
      ),
      (payWays) {
        int? code(Map p) => (p['Code_PW'] as num?)?.toInt();
        final keep = payWays.any((p) => code(p) == state.selectedCodePw);
        emit(
          state.copyWith(
            payWaysStatus: Status.success,
            payWays: payWays,
            selectedCodePw: keep
                ? state.selectedCodePw
                : (payWays.map(code).whereType<int>().firstOrNull ?? 0),
          ),
        );
      },
    );
  }

  Future<void> _loadBondTypes(
    int branchId,
    Emitter<InvoiceCollectionState> emit,
  ) async {
    final result = await _dataSource.getBondTypesByBranch(branchId);
    await result.fold((_) async {
      final globalResult = await _dataSource.getBondTypes();
      globalResult.fold(
        (failure) => emit(
          state.copyWith(
            bondTypesStatus: Status.failure,
            errorMessage: failure.message,
          ),
        ),
        (bondTypes) => _emitBondTypes(bondTypes, emit),
      );
    }, (bondTypes) async => _emitBondTypes(bondTypes, emit));
  }

  void _emitBondTypes(
    List<BondTypeModel> bondTypes,
    Emitter<InvoiceCollectionState> emit,
  ) {
    final first =
        bondTypes
            .where((b) => b.voucherType == state.selectedVoucherType)
            .firstOrNull ??
        (bondTypes.isNotEmpty ? bondTypes.first : null);
    emit(
      state.copyWith(
        bondTypesStatus: Status.success,
        bondTypes: bondTypes,
        selectedVoucherType: first?.voucherType ?? 0,
        selectedBankName: first?.customerName ?? '',
      ),
    );
  }

  Future<void> _onBranchChanged(
    CollectionBranchChanged event,
    Emitter<InvoiceCollectionState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedBranchId: event.branchId,
        bondTypesStatus: Status.loading,
      ),
    );
    await _loadBondTypes(event.branchId, emit);
  }

  void _onCurrencyChanged(
    CollectionCurrencyChanged event,
    Emitter<InvoiceCollectionState> emit,
  ) {
    emit(
      state.copyWith(
        selectedCurrencyId: event.currencyId,
        selectedCurrencyRate: event.rate,
      ),
    );
  }

  void _onPayWayChanged(
    CollectionPayWayChanged event,
    Emitter<InvoiceCollectionState> emit,
  ) {
    emit(state.copyWith(selectedCodePw: event.codePw));
  }

  void _onBondTypeChanged(
    CollectionBondTypeChanged event,
    Emitter<InvoiceCollectionState> emit,
  ) {
    emit(
      state.copyWith(
        selectedVoucherType: event.voucherType,
        selectedBankName: event.bankName,
      ),
    );
  }

  void _onInvoiceLinked(
    CollectionInvoiceLinked event,
    Emitter<InvoiceCollectionState> emit,
  ) {
    emit(
      state.copyWith(
        invoiceId: event.invoiceId,
        invoiceNo: event.invoiceNo,
        voucherValue: event.voucherValue,
        customerName: event.customerName,
        acId: event.acId,
      ),
    );
  }

  void _onCustomerSearched(
    CollectionCustomerSearched event,
    Emitter<InvoiceCollectionState> emit,
  ) {
    emit(state.copyWith(acId: event.acId, customerName: event.acName));
  }

  bool _rejectIncomplete(
    CollectionRequestModel request,
    Emitter<InvoiceCollectionState> emit,
  ) {
    final missing = request.missingRequiredKey;
    if (missing == null) return false;
    emit(state.copyWith(submitStatus: Status.initial));
    emit(state.copyWith(submitStatus: Status.failure, errorMessage: missing));
    return true;
  }

  Future<void> _onSubmit(
    SubmitCollection event,
    Emitter<InvoiceCollectionState> emit,
  ) async {
    if (state.submitStatus == Status.loading) return;
    if (_rejectIncomplete(event.request, emit)) return;
    emit(state.copyWith(submitStatus: Status.loading));
    final result = await _dataSource.addCollection(event.request);
    result.fold(
      (failure) {
        debugPrint('Invoice collection submission failed: ${failure.message}');
        emit(
          state.copyWith(
            submitStatus: Status.failure,
            errorMessage: WriteOutcome.messageFor(failure),
          ),
        );
      },
      (voucher) => emit(
        state.copyWith(submitStatus: Status.success, voucherResponse: voucher),
      ),
    );
  }

  Future<void> _onEdit(
    EditCollection event,
    Emitter<InvoiceCollectionState> emit,
  ) async {
    if (state.submitStatus == Status.loading) return;
    if (_rejectIncomplete(event.request, emit)) return;
    emit(state.copyWith(submitStatus: Status.loading));
    final result = await _dataSource.editCollection(event.request);
    result.fold(
      (failure) => emit(
        state.copyWith(
          submitStatus: Status.failure,
          errorMessage: WriteOutcome.messageFor(failure),
        ),
      ),
      (voucher) => emit(
        state.copyWith(submitStatus: Status.success, voucherResponse: voucher),
      ),
    );
  }
}
