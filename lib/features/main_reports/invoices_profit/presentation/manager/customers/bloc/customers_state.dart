import '../../../../invoice_profit_imports.dart';

typedef CustomersState = LookupState<CustomerModel, int>;

extension CustomersStateX on CustomersState {
  List<CustomerModel> get customers => items;
  int? get selectedCustomerId => selected;
  CustomerModel? get selectedCustomer => selectedWhere((c) => c.acID);
}
