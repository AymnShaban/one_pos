import '../../../revenue_analysis_import.dart';

typedef RevenueAccountsState = LookupState<RevenueAccountModel, int>;

extension RevenueAccountsStateX on RevenueAccountsState {
  List<RevenueAccountModel> get accounts => items;
  int? get selectedAccountId => selected;
  RevenueAccountModel? get selectedAccount => selectedWhere((item) => item.id);
}
