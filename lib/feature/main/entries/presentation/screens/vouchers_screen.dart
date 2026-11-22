import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/widgets/state_views/state_views.dart';
import '../../../main_reports/branch_profit_report/branch_profit_import.dart';
import '../../entries_imports.dart';
import '../helpers/voucher_request_builder.dart';
import '../widgets/voucher_creation_form.dart';
import '../widgets/voucher_creation_listeners.dart';
import '../widgets/voucher_success_dialog.dart';

class VoucherCreationScreen extends StatefulWidget {
  const VoucherCreationScreen({super.key});

  @override
  State<VoucherCreationScreen> createState() => _VoucherCreationScreenState();
}

class _VoucherCreationScreenState extends State<VoucherCreationScreen> {
  static const String _defaultEntryType = 'سند قبض نقدي';

  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  final _receivedFromController = TextEditingController();
  final _checkNumberController = TextEditingController();
  final _discountValueController = TextEditingController();

  VoucherFormState _form = VoucherFormState(selectedDate: DateTime.now());

  @override
  void initState() {
    super.initState();
    _loadPatterns(1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BranchesBloc>().add(LoadBranches());
      _loadCurrencies();
      _loadPersonAccounts();
      _loadMainAccounts();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    _receivedFromController.dispose();
    _checkNumberController.dispose();
    _discountValueController.dispose();
    super.dispose();
  }

  void _update(VoucherFormState Function(VoucherFormState form) change) {
    setState(() => _form = change(_form));
  }

  void _loadCurrencies() => context.read<CurrenciesBloc>().add(LoadCurrencies());

  void _loadPersonAccounts() => context.read<MainAccountsBloc>().add(LoadMainAccounts());

  void _loadMainAccounts() {
    context.read<FillAccountsBloc>().add(
      LoadFillAccounts(
        entryType: _form.selectedPattern?.arName?.toString() ?? _defaultEntryType,
        branchId: _form.selectedBranchId ?? 0,
      ),
    );
  }

  void _loadPatterns(int vouchTypeId) {
    _update((f) => f.copyWith(isLoadingPatterns: true));
    context.read<EntriesBloc>().add(LoadVouchers(vouchTypeId: vouchTypeId));
  }

  void _loadPersonAccountBalance(int acId) {
    _update((f) => f.copyWith(isLoadingPersonBalance: true));
    final bloc = context.read<MainAccountsBloc>()..add(LoadMainAccountBalance(acId: acId));
    final balance = bloc.accountBalance;
    if (balance != null) {
      final value = _form.isCreditVoucher ? balance.credit : balance.debit;
      _amountController.text = value.toStringAsFixed(3);
    }
    _update((f) => f.copyWith(
          personAccountBalance: () => balance,
          isLoadingPersonBalance: false,
          validateAmount: balance != null ? false : f.validateAmount,
        ));
  }

  bool _validateForm() {
    final amount = double.tryParse(_amountController.text.replaceAll(',', '.'));
    final currencyMissing = context.read<CurrenciesBloc>().state.selectedCurrencyId == null;
    _update((f) => f.copyWith(
          validatePattern: f.selectedPattern == null ? true : f.validatePattern,
          validateCurrency: currencyMissing ? true : f.validateCurrency,
          validatePersonAccount: f.selectedPersonAccount == null ? true : f.validatePersonAccount,
          validateMainAccount: f.selectedMainAccount == null ? true : f.validateMainAccount,
          validateAmount: (amount == null || amount <= 0) ? true : f.validateAmount,
        ));
    final isValid = _form.selectedPattern != null &&
        !currencyMissing &&
        _form.selectedPersonAccount != null &&
        _form.selectedMainAccount != null &&
        amount != null &&
        amount > 0;
    if (!isValid) context.showErrorMessage('please_fill_required_fields'.tr());
    return isValid;
  }

  void _createVoucher() {
    if (!_validateForm()) return;
    final request = buildVoucherRequest(
      amount: parseVoucherNumber(_amountController.text),
      currencyState: context.read<CurrenciesBloc>().state,
      isCredit: _form.isCreditVoucher,
      pattern: _form.selectedPattern,
      personAccount: _form.selectedPersonAccount,
      mainAccount: _form.selectedMainAccount,
      date: _form.selectedDate,
      checkDueDate: _form.checkDueDate,
      branchId: _form.selectedBranchId,
      discountText: _discountValueController.text,
      notes: _notesController.text,
      checkNumber: _checkNumberController.text,
      receivedFrom: _receivedFromController.text,
    );
    context.read<VoucherCreationBloc>().add(CreateVoucher(request: request));
  }

  void _resetForm() {
    for (final controller in [
      _amountController,
      _notesController,
      _receivedFromController,
      _checkNumberController,
      _discountValueController,
    ]) {
      controller.clear();
    }
    setState(() => _form = VoucherFormState(selectedDate: DateTime.now()));
    context.read<VoucherCreationBloc>().add(ResetVoucherCreation());
    context.read<FillAccountsBloc>().add(ClearFillAccounts());
    context.read<MainAccountsBloc>().add(ClearMainAccounts());
    _loadPatterns(1);
    _loadCurrencies();
    _loadPersonAccounts();
    _loadMainAccounts();
  }

  void _onSuccessDone() {
    _resetForm();
    _loadPersonAccounts();
    _loadMainAccounts();
    _loadCurrencies();
    _loadPatterns(1);
    _loadCurrencies();
    _loadPersonAccounts();
    _loadMainAccounts();
  }

  void _onVoucherTypeChanged(int typeId) {
    _update((f) => f.clearSelections().copyWith(selectedVoucherTypeId: typeId, patterns: const []));
    _loadPatterns(typeId);
    _loadCurrencies();
    _loadPersonAccounts();
    _loadMainAccounts();
  }

  void _onPatternsLoaded(List<VoucherTypeModel> patterns) {
    _update((f) => f.copyWith(
          patterns: patterns,
          isLoadingPatterns: false,
          selectedPattern: patterns.isNotEmpty ? () => patterns.first : null,
          validatePattern: patterns.isNotEmpty ? false : f.validatePattern,
        ));
    if (patterns.isNotEmpty) _loadMainAccounts();
  }

  void _onPersonAccountSelected(AccountModel? account) {
    _amountController.clear();
    _update((f) => f.copyWith(
          selectedPersonAccount: () => account,
          validatePersonAccount: false,
          personAccountBalance: () => null,
        ));
    if (account != null) _loadPersonAccountBalance(account.acID ?? 0);
  }

  void _onBranchLoaded(BranchModel branch) {
    _update((f) => f.copyWith(selectedBranchId: () => branch.id));
    _loadMainAccounts();
    _loadPersonAccounts();
  }

  @override
  Widget build(BuildContext context) {
    return VoucherCreationListeners(
      onVoucherCreated: (response) =>
          VoucherSuccessDialog.show(context, response: response, onDone: _onSuccessDone),
      onPatternsLoaded: _onPatternsLoaded,
      onPatternsFailed: () => _update((f) => f.copyWith(isLoadingPatterns: false)),
      onMainAccountsLoaded: (accounts) {
        if (accounts.isEmpty || _form.selectedMainAccount != null) return;
        _update((f) => f.copyWith(selectedMainAccount: () => accounts.first, validateMainAccount: false));
      },
      onFirstBranchLoaded: _onBranchLoaded,
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: GradientAppBar(
          title: 'create_voucher'.tr(),
          subtitle: 'enter_voucher_details'.tr(),
          accentIcon: Container(
            width: 34.w,
            height: 34.h,
            decoration: BoxDecoration(color: AppColors.blue, borderRadius: BorderRadius.circular(10.r)),
            child: Icon(Icons.receipt_long, color: AppColors.white, size: 16.sp),
          ),
        ),
        body: Stack(
          children: [
            VoucherCreationForm(
              form: _form,
              controllers: VoucherFormControllers(
                amount: _amountController,
                notes: _notesController,
                checkNumber: _checkNumberController,
                discount: _discountValueController,
              ),
              onChanged: _update,
              onVoucherTypeChanged: _onVoucherTypeChanged,
              onPersonAccountSelected: _onPersonAccountSelected,
              onReloadMainAccounts: _loadMainAccounts,
            ),
            BlocSelector<VoucherCreationBloc, BaseState<PostEntryResponseModel>, bool>(
              selector: (state) => state.status == Status.loading,
              builder: (_, isLoading) => isLoading ? const AppLoadingOverlay() : const SizedBox.shrink(),
            ),
          ],
        ),
        floatingActionButton: BlocSelector<VoucherCreationBloc, BaseState<PostEntryResponseModel>, bool>(
          selector: (state) => state.status == Status.loading,
          builder: (_, isLoading) => VoucherSaveButton(isLoading: isLoading, onPressed: _createVoucher),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }
}
