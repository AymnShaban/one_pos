import '../../entries_imports.dart';

typedef VoucherFormUpdater = void Function(VoucherFormState Function(VoucherFormState form) change);

class VoucherFormState {
  VoucherFormState({
    required this.selectedDate,
    this.selectedVoucherTypeId = 1,
    this.selectedPattern,
    this.patterns = const [],
    this.isLoadingPatterns = false,
    this.selectedPersonAccount,
    this.selectedMainAccount,
    this.checkDueDate,
    this.selectedBranchId,
    this.personAccountBalance,
    this.isLoadingPersonBalance = false,
    this.validateAmount = false,
    this.validatePersonAccount = false,
    this.validateMainAccount = false,
    this.validateCurrency = false,
    this.validatePattern = false,
  });

  final int selectedVoucherTypeId;
  final VoucherTypeModel? selectedPattern;
  final List<VoucherTypeModel> patterns;
  final bool isLoadingPatterns;
  final AccountModel? selectedPersonAccount;
  final AccountModel? selectedMainAccount;
  final DateTime selectedDate;
  final DateTime? checkDueDate;
  final int? selectedBranchId;
  final AccountBalanceModel? personAccountBalance;
  final bool isLoadingPersonBalance;
  final bool validateAmount;
  final bool validatePersonAccount;
  final bool validateMainAccount;
  final bool validateCurrency;
  final bool validatePattern;

  late final List<String> patternNames =
      patterns.map((p) => p.arName ?? p.enName ?? '').toList(growable: false);

  bool get isCreditVoucher => selectedVoucherTypeId == 1;

  bool get showCheckFields {
    final pattern = selectedPattern;
    if (pattern == null) return false;
    final name = pattern.arName?.toLowerCase() ?? '';
    final enName = pattern.enName?.toLowerCase() ?? '';
    return name.contains('شيك') || enName.contains('check');
  }

  VoucherFormState clearSelections() {
    return copyWith(
      selectedPattern: () => null,
      selectedPersonAccount: () => null,
      selectedMainAccount: () => null,
      personAccountBalance: () => null,
    );
  }

  VoucherFormState copyWith({
    int? selectedVoucherTypeId,
    ValueGetter<VoucherTypeModel?>? selectedPattern,
    List<VoucherTypeModel>? patterns,
    bool? isLoadingPatterns,
    ValueGetter<AccountModel?>? selectedPersonAccount,
    ValueGetter<AccountModel?>? selectedMainAccount,
    DateTime? selectedDate,
    DateTime? checkDueDate,
    ValueGetter<int?>? selectedBranchId,
    ValueGetter<AccountBalanceModel?>? personAccountBalance,
    bool? isLoadingPersonBalance,
    bool? validateAmount,
    bool? validatePersonAccount,
    bool? validateMainAccount,
    bool? validateCurrency,
    bool? validatePattern,
  }) {
    return VoucherFormState(
      selectedVoucherTypeId: selectedVoucherTypeId ?? this.selectedVoucherTypeId,
      selectedPattern: selectedPattern != null ? selectedPattern() : this.selectedPattern,
      patterns: patterns ?? this.patterns,
      isLoadingPatterns: isLoadingPatterns ?? this.isLoadingPatterns,
      selectedPersonAccount:
          selectedPersonAccount != null ? selectedPersonAccount() : this.selectedPersonAccount,
      selectedMainAccount: selectedMainAccount != null ? selectedMainAccount() : this.selectedMainAccount,
      selectedDate: selectedDate ?? this.selectedDate,
      checkDueDate: checkDueDate ?? this.checkDueDate,
      selectedBranchId: selectedBranchId != null ? selectedBranchId() : this.selectedBranchId,
      personAccountBalance:
          personAccountBalance != null ? personAccountBalance() : this.personAccountBalance,
      isLoadingPersonBalance: isLoadingPersonBalance ?? this.isLoadingPersonBalance,
      validateAmount: validateAmount ?? this.validateAmount,
      validatePersonAccount: validatePersonAccount ?? this.validatePersonAccount,
      validateMainAccount: validateMainAccount ?? this.validateMainAccount,
      validateCurrency: validateCurrency ?? this.validateCurrency,
      validatePattern: validatePattern ?? this.validatePattern,
    );
  }
}
