import '../../../customer_account_imports.dart';

typedef CustomerAccountReportSourceState =
    LookupState<CustomerAccountReportSourceModel, int>;

extension CustomerAccountReportSourceStateX
    on CustomerAccountReportSourceState {
  Set<int> get selectedItems => selection;
  int? get selectedItem => selected;
  bool get hasItems => items.isNotEmpty;
  CustomerAccountReportSourceModel? get selectedReportSource =>
      selectedWhere((item) => item.value);

  List<CustomerAccountReportSourceModel> get selectedReportSources =>
      items.where((item) => selection.contains(item.value)).toList();
}
