import '../../../receipts_and_payments_movement_report_import.dart';

typedef DeliveredToState = LookupState<DeliveredToModel, String>;

extension DeliveredToStateX on DeliveredToState {
  Set<String> get selectedItems => selection;
  String? get selectedItem => selected;
  bool get hasItems => items.isNotEmpty;
  DeliveredToModel? get selectedDeliveredTo =>
      selectedWhere((item) => item.name);
}
