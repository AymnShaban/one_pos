import '../../../receipts_and_payments_movement_report_import.dart';

typedef ReceivedFromState = LookupState<ReceivedFromModel, String>;

extension ReceivedFromStateX on ReceivedFromState {
  Set<String> get selectedItems => selection;
  String? get selectedItem => selected;
  bool get hasItems => items.isNotEmpty;
  ReceivedFromModel? get selectedReceivedFrom =>
      selectedWhere((item) => item.name);
}
