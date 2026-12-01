import '../../../../invoice_profit_imports.dart';

typedef PayWaysState = LookupState<PayWayModel, int>;

extension PayWaysStateX on PayWaysState {
  List<PayWayModel> get payWays => items;
  int? get selectedPayWayId => selected;
  Set<int> get selectedPayWayIds => selection;
  bool get hasPayWays => items.isNotEmpty;
  PayWayModel? get selectedPayWay => selectedWhere((p) => p.pwid);
}
