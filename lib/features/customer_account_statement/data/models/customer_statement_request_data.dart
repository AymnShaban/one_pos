import '../../../../core/network/config/network_config.dart';

class CustomerStatementRequestData {
  final String? selectedMainAccountDto;
  final String? selectedFromAccountDto;
  final String? selectedToAccountDto;
  final String? selectedCurrencyDto;
  final String? currencyRate;
  final String? fromDate;
  final String? toDate;
  final String? selectedCostCenterDto;
  final String? selectedCmbBranchDto;
  final String? txtContain;
  final String? txtNotContain;
  final String? cultureName;
  final bool? chkShowPayBillChecked;
  final bool? chkGeneralChecked;
  final bool? chkLastConfirmityChecked;
  final bool? chkCBranchChecked;
  final bool? chkRefChecked;
  final bool? chkShowQtyChecked;
  final bool? chkZeroInvoicesChecked;
  final bool? chkOrderOperationsAccordingToInputChecked;
  final bool? chkDisplayBalanceAgesChecked;
  final bool? chkPreviousBalanceChecked;
  final bool? chkShowDeputyChecked;
  final bool? chkShowCheckChecked;
  final bool? chkShowNotes2Checked;
  final bool? chkPayConditionChecked;
  final bool? chkGroupByEntryChecked;
  final bool? chkShowNotesChecked;
  final bool? chkPhoneChecked;
  final bool? checkBox1Checked;
  final bool? chkFaxChecked;
  final bool? chkMailChecked;
  final bool? chkShowbudgetChecked;
  final bool? chkMultiDbChecked;
  final bool? chkAllSourcesChecked;

  CustomerStatementRequestData({
    this.selectedMainAccountDto,
    this.selectedFromAccountDto,
    this.selectedToAccountDto,
    this.selectedCurrencyDto,
    this.currencyRate,
    this.fromDate,
    this.toDate,
    this.selectedCostCenterDto,
    this.selectedCmbBranchDto,
    this.txtContain,
    this.txtNotContain,
    this.cultureName,
    this.chkShowPayBillChecked,
    this.chkGeneralChecked,
    this.chkLastConfirmityChecked,
    this.chkCBranchChecked,
    this.chkRefChecked,
    this.chkShowQtyChecked,
    this.chkZeroInvoicesChecked,
    this.chkOrderOperationsAccordingToInputChecked,
    this.chkDisplayBalanceAgesChecked,
    this.chkPreviousBalanceChecked,
    this.chkShowDeputyChecked,
    this.chkShowCheckChecked,
    this.chkShowNotes2Checked,
    this.chkPayConditionChecked,
    this.chkGroupByEntryChecked,
    this.chkShowNotesChecked,
    this.chkPhoneChecked,
    this.checkBox1Checked,
    this.chkFaxChecked,
    this.chkMailChecked,
    this.chkShowbudgetChecked,
    this.chkMultiDbChecked,
    this.chkAllSourcesChecked,
  });

  factory CustomerStatementRequestData.fromJson(Map<String, dynamic> json) {
    return CustomerStatementRequestData(
      selectedMainAccountDto: json['SelectedMainAccountDto'] as String?,
      selectedFromAccountDto: json['SelectedFromAccountDto'] as String?,
      selectedToAccountDto: json['SelectedToAccountDto'] as String?,
      selectedCurrencyDto: json['SelectedCurrencyDto'] as String?,
      currencyRate: json['CurrencyRate'] as String?,
      fromDate: json['FromDate'] as String?,
      toDate: json['ToDate'] as String?,
      selectedCostCenterDto: json['SelectedCostCenterDto'] as String?,
      selectedCmbBranchDto: json['SelectedCmbBranchDto'] as String?,
      txtContain: json['TxtContain'] as String?,
      txtNotContain: json['TxtNotContain'] as String?,
      cultureName: json['CultureName'] as String?,
      chkShowPayBillChecked: json['chkShowPayBillChecked'] as bool?,
      chkGeneralChecked: json['chk_GeneralChecked'] as bool?,
      chkLastConfirmityChecked: json['chk_LastConfirmityChecked'] as bool?,
      chkCBranchChecked: json['chk_CBranchChecked'] as bool?,
      chkRefChecked: json['chk_RefChecked'] as bool?,
      chkShowQtyChecked: json['chk_ShowQtyChecked'] as bool?,
      chkZeroInvoicesChecked: json['chk_ZeroInvoicesChecked'] as bool?,
      chkOrderOperationsAccordingToInputChecked:
          json['chk_OrderOperationsAccordingToInputChecked'] as bool?,
      chkDisplayBalanceAgesChecked:
          json['chk_DisplayBalanceAgesChecked'] as bool?,
      chkPreviousBalanceChecked: json['chk_PreviousBalanceChecked'] as bool?,
      chkShowDeputyChecked: json['chk_ShowDeputyChecked'] as bool?,
      chkShowCheckChecked: json['chk_ShowCheckChecked'] as bool?,
      chkShowNotes2Checked: json['chk_ShowNotes2Checked'] as bool?,
      chkPayConditionChecked: json['chk_PayConditionChecked'] as bool?,
      chkGroupByEntryChecked: json['chk_GroupByEntryChecked'] as bool?,
      chkShowNotesChecked: json['chk_ShowNotesChecked'] as bool?,
      chkPhoneChecked: json['ChkPhoneChecked'] as bool?,
      checkBox1Checked: json['CheckBox1Checked'] as bool?,
      chkFaxChecked: json['ChkFaxChecked'] as bool?,
      chkMailChecked: json['ChkMailChecked'] as bool?,
      chkShowbudgetChecked: json['chk_ShowbudgetChecked'] as bool?,
      chkMultiDbChecked: json['chk_MultiDbChecked'] as bool?,
      chkAllSourcesChecked: json['chk_AllSourcesChecked'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'SelectedMainAccountDto': selectedMainAccountDto ?? '',
      'SelectedFromAccountDto': selectedFromAccountDto ?? '',
      'SelectedToAccountDto': selectedToAccountDto ?? '',
      'SelectedCurrencyDto': selectedCurrencyDto ?? '1',
      'CurrencyRate': currencyRate ?? '1',
      'FromDate': fromDate ?? '',
      'ToDate': toDate ?? '',
      'SelectedCostCenterDto': selectedCostCenterDto ?? '',
      'SelectedCmbBranchDto': selectedCmbBranchDto ?? '',
      'TxtContain': txtContain ?? '',
      'TxtNotContain': txtNotContain ?? '',
      'CultureName': cultureName ?? NetworkConfig.requestLanguage,
      'chkShowPayBillChecked': chkShowPayBillChecked ?? true,
      'chk_GeneralChecked': chkGeneralChecked ?? false,
      'chk_LastConfirmityChecked': chkLastConfirmityChecked ?? false,
      'chk_CBranchChecked': chkCBranchChecked ?? false,
      'chk_RefChecked': chkRefChecked ?? false,
      'chk_ShowQtyChecked': chkShowQtyChecked ?? false,
      'chk_ZeroInvoicesChecked': chkZeroInvoicesChecked ?? false,
      'chk_OrderOperationsAccordingToInputChecked':
          chkOrderOperationsAccordingToInputChecked ?? true,
      'chk_DisplayBalanceAgesChecked': chkDisplayBalanceAgesChecked ?? false,
      'chk_PreviousBalanceChecked': chkPreviousBalanceChecked ?? false,
      'chk_ShowDeputyChecked': chkShowDeputyChecked ?? false,
      'chk_ShowCheckChecked': chkShowCheckChecked ?? false,
      'chk_ShowNotes2Checked': chkShowNotes2Checked ?? false,
      'chk_PayConditionChecked': chkPayConditionChecked ?? false,
      'chk_GroupByEntryChecked': chkGroupByEntryChecked ?? false,
      'chk_ShowNotesChecked': chkShowNotesChecked ?? false,
      'ChkPhoneChecked': chkPhoneChecked ?? false,
      'CheckBox1Checked': checkBox1Checked ?? false,
      'ChkFaxChecked': chkFaxChecked ?? false,
      'ChkMailChecked': chkMailChecked ?? false,
      'chk_ShowbudgetChecked': chkShowbudgetChecked ?? false,
      'chk_MultiDbChecked': chkMultiDbChecked ?? false,
      'chk_AllSourcesChecked': chkAllSourcesChecked ?? false,
    };
  }
}
