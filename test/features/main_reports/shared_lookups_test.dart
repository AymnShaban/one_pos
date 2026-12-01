import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/main_reports/shared/lookups/data/models/customer_model.dart';
import 'package:one_pos/features/main_reports/shared/lookups/data/models/user_model.dart';

const _dir = 'lib/features/main_reports/shared/lookups/data/models';

void main() {
  test('ARCH-002: shared lookup models do not import any feature code', () {
    final files = Directory(_dir).listSync().whereType<File>().toList();
    expect(files.length, 12);
    for (final f in files) {
      final imports = f
          .readAsLinesSync()
          .where((l) => l.startsWith('import '))
          .toList();
      expect(
        imports.where(
          (l) => l.contains('features/') || RegExp(r"'(../){4}").hasMatch(l),
        ),
        isEmpty,
        reason: f.path,
      );
    }
  });

  test('ARCH-002: no lookup model is left in invoices_profit', () {
    final left =
        Directory('lib/features/main_reports/invoices_profit/data/models')
            .listSync()
            .map((e) => e.uri.pathSegments.last)
            .where(
              (n) => const {
                'bill_source_model.dart',
                'customer_model.dart',
                'employee_model.dart',
                'parent_account_model.dart',
                'pay_way_model.dart',
                'user_model.dart',
              }.contains(n),
            );
    expect(left, isEmpty);
  });

  test('ARCH-002: the sales branch bloc no longer shares the reports name', () {
    final hits = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (RegExp(r'\bBranchBloc\b').hasMatch(f.readAsStringSync())) {
        hits.add(f.path);
      }
    }
    expect(hits, isEmpty);
  });

  test('ARCH-002: moved models keep their JSON contract', () {
    final customer = CustomerModel.fromJson(const {
      'acID': 12,
      'acCode': 'C12',
      'acName': 'عميل',
      'acEName': 'Customer',
    });
    expect(customer.acID, 12);
    expect(customer.toJson()['acID'], 12);
    expect(
      UserModel.fromJson(const {'fullUserName': 'Ali'}).fullUserName,
      'Ali',
    );
  });
}
