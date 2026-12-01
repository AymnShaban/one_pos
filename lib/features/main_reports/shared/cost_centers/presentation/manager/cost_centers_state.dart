import '../../../shared_imports.dart';

typedef CostCentersState = LookupState<CostCenterModel, int>;

extension CostCentersStateX on CostCentersState {
  List<CostCenterModel> get costCenters => items;
  int? get selectedCostCenterId => selected;
  CostCenterModel? get selectedCostCenter => selectedWhere((item) => item.coID);
  Set<int> get selectedCostCenterIds => selection;
  bool get hasCostCenters => items.isNotEmpty;
}
