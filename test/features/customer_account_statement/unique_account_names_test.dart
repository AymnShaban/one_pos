import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/customer_account_statement/customer_account_imports.dart';
import 'package:one_pos/features/customer_account_statement/presentation/widgets/statement_account_selectors.dart';

void main() {
  test('unique names keep plain names unchanged', () {
    const accounts = [
      CustomerSupplierModel(acId: 1, acCode: '101', acName: 'أحمد'),
      CustomerSupplierModel(acId: 2, acCode: '102', acName: 'سالم'),
    ];
    expect(uniqueAccountNames(accounts), ['أحمد', 'سالم']);
  });

  test('duplicate names map back to their own account by index', () {
    const accounts = [
      CustomerSupplierModel(acId: 1, acCode: '101', acName: 'محمد'),
      CustomerSupplierModel(acId: 2, acCode: '202', acName: 'محمد'),
      CustomerSupplierModel(acId: 3, acCode: '', acName: 'علي'),
      CustomerSupplierModel(acId: 4, acCode: '', acName: 'علي'),
    ];
    final names = uniqueAccountNames(accounts);
    expect(names.toSet(), hasLength(accounts.length));
    expect(names[0], 'محمد (101)');
    expect(names[1], 'محمد (202)');
    for (var i = 0; i < accounts.length; i++) {
      expect(accounts[names.indexOf(names[i])].acId, accounts[i].acId);
    }
  });
}
