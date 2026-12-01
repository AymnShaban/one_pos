import '../../../../invoice_profit_imports.dart';

typedef BillSourcesState = LookupState<BillSourceModel, int>;

extension BillSourcesStateX on BillSourcesState {
  List<BillSourceModel> get billSources => items;
  int? get selectedBillSourceId => selected;
  bool get isAllSelected => allSelected;
  BillSourceModel? get selectedBillSource => selectedWhere((s) => s.code);
}
