import '../../../shared_imports.dart';

typedef ReportSourceState = LookupState<ReportSourceModel, int>;

extension ReportSourceStateX on ReportSourceState {
  Set<int> get selectedItems => selection;
  int? get selectedItem => selected;
  bool get hasItems => items.isNotEmpty;
  ReportSourceModel? get selectedReportSource =>
      selectedWhere((item) => item.frmNum);
}
