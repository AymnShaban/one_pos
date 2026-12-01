import '../../../expense_analysis_imports.dart';

typedef ExpenseAccountsState = LookupState<ExpenseAccountModel, int>;

extension ExpenseAccountsStateX on ExpenseAccountsState {
  List<ExpenseAccountModel> get accounts => items;
  int? get selectedAccountId => selected;
  ExpenseAccountModel? get selectedAccount => selectedWhere((item) => item.id);
}
