import '../../../../invoice_profit_imports.dart';

typedef EmployeesState = LookupState<EmployeeModel, String>;

extension EmployeesStateX on EmployeesState {
  List<EmployeeModel> get employees => items;
  String? get selectedEmployeeId => selected;
  Set<String> get selectedEmployeeIds => selection;
  bool get hasEmployees => items.isNotEmpty;
  EmployeeModel? get selectedEmployee => selectedWhere((e) => e.empId);
}
