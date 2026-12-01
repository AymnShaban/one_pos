import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/invoice_collection/invoice_collection_imports.dart';

void main() {
  test('camelCase pay ways from the server get the keys the form reads', () {
    final p = InvoiceCollectionDataSourceImpl.normalizePayWay({
      'pwid': 1,
      'code_PW': 1,
      'name_PW': 'نقدا',
      'eName_PW': 'Cash',
    });
    expect(p['Code_PW'], 1);
    expect(p['Name_PW'], 'نقدا');
    expect(p['EName_PW'], 'Cash');
    expect(p['code_PW'], 1);
  });

  test('PascalCase pay ways are left unchanged', () {
    final p = InvoiceCollectionDataSourceImpl.normalizePayWay({
      'Code_PW': 2,
      'Name_PW': 'شبكة',
    });
    expect(p['Code_PW'], 2);
    expect(p.containsKey('EName_PW'), isFalse);
  });

  test('a pay way without a code never crashes the selection', () {
    const state = InvoiceCollectionState(
      payWays: [
        {'Name_PW': 'x'},
      ],
      selectedCodePw: 1,
    );
    expect(state.selectedPayWay, isNull);
  });
}
