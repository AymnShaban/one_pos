import '../../../../invoice_profit_imports.dart';

typedef ParentAccountsState = LookupState<ParentAccountModel, int>;

extension ParentAccountsStateX on ParentAccountsState {
  List<ParentAccountModel> get parentAccounts => items;
  int? get selectedParentAccountId => selected;
  ParentAccountModel? get selectedParentAccount => selectedWhere((a) => a.acID);
}
