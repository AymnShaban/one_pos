import '../../../../invoice_profit_imports.dart';

typedef UsersState = LookupState<UserModel, String>;

extension UsersStateX on UsersState {
  List<UserModel> get users => items;
  String? get selectedUserName => selected;
  Set<String> get selectedUserNames => selection;
  bool get hasUsers => items.isNotEmpty;
  UserModel? get selectedUser => selectedWhere((u) => u.fullUserName);
}
