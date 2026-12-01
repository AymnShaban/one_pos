import '../../../item_movement_balance_import.dart';

typedef MaterialGroupMotionReportSourceState =
    LookupState<MaterialGroupMotionReportSourceModel, int>;

extension MaterialGroupMotionReportSourceStateX
    on MaterialGroupMotionReportSourceState {
  Set<int> get selectedItems => selection;
  int? get selectedItem => selected;
  bool get hasItems => items.isNotEmpty;
  MaterialGroupMotionReportSourceModel? get selectedReportSource =>
      selectedWhere((item) => item.frmNum);
}
