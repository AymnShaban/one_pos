import '../../../items_movement_import.dart';

typedef MTIReportSourceState = LookupState<MTIReportSourceModel, String>;

extension MTIReportSourceStateX on MTIReportSourceState {
  Set<String> get selectedItems => selection;
  String? get selectedItem => selected;
  bool get hasItems => items.isNotEmpty;
  MTIReportSourceModel? get selectedReportSource =>
      selectedWhere((item) => item.name);
}
