import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/customer_account_statement/data/models/customer_account_response_model.dart';
import 'package:one_pos/features/customer_account_statement/presentation/printing/statement_print_job.dart';
import 'package:one_pos/features/customer_account_statement/presentation/screens/customer_account_statement_details_screen.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart';

import '../../helpers/pump_app.dart';
import 'document_print_fakes.dart';
import 'report_print_test_kit.dart';

CustomerAccountStatementResponseModel account(
  String name,
  int rows, {
  double amount = 100,
}) => CustomerAccountStatementResponseModel(
  acCode: 'C-$name',
  acName: 'حساب $name',
  acEName: 'Account $name',
  customerAccountsReportResultDtos: [
    const CustomerAccountStatementItemModel(
      balance: '50',
      notes: 'الرصــــيد الســــابق',
    ),
    ...List.generate(
      rows,
      (i) => CustomerAccountStatementItemModel(
        document: 'INV-$name-$i',
        date: '2026-02-0${i % 9 + 1}',
        debit: '${i.isEven ? amount : 0}',
        credit: '${i.isOdd ? amount / 2 : 0}',
        balance: '${50 + amount * (i + 1)}',
        notes: 'فاتورة بيع رقم $i',
      ),
    ),
  ],
);

final filters = DocumentReportFilters(
  fromDate: DateTime(2026, 1, 1),
  toDate: DateTime(2026, 3, 31),
);

void main() {
  group('multi-account data accuracy', () {
    test('every returned account is printed with its own totals', () {
      final d = StatementPrintJob.data(
        [account('A', 2), account('B', 3)],
        filters,
        isAr: true,
      );
      expect(d.accounts.map((a) => a.name), ['حساب A', 'حساب B']);
      expect(d.accounts[0].rows.length, 3);
      expect(d.accounts[1].rows.length, 4);
      expect(d.accounts[0].opening, '50.000');
      expect(d.accounts[0].totals[1].value, '100.000');
      expect(d.accounts[0].totals[2].value, '50.000');
    });

    test('names follow the language and opening row is labelled', () {
      final d = StatementPrintJob.data([account('A', 1)], filters, isAr: false);
      expect(d.accounts.single.name, 'Account A');
      expect(d.accounts.single.rows.first[0], 'opening_balance');
    });
  });

  layoutMatrix(
    'statement',
    (doc) => StatementPrintJob.build(
      doc,
      statements: [account('A', 40, amount: 98765432.125), account('B', 5)],
      filters: filters,
    ),
    expectText: 'INV-B-4',
  );

  testWidgets('results show every account and switch between them', (t) async {
    await pumpApp(
      t,
      ClientStatementResultsScreen(
        statements: [account('A', 2), account('B', 3)],
        fromDate: DateTime(2026, 1, 1),
        toDate: DateTime(2026, 3, 31),
        filters: filters,
      ),
      registerDependencies: (g) =>
          registerPrinting(g, FakePort(), memoryPrefs()),
    );
    await settlePrinting(t);
    expect(takeLayoutErrors(t), isEmpty);
    expect(
      find.byKey(const ValueKey('statement_account_switcher')),
      findsOneWidget,
    );
    expect(find.text('Account A'), findsWidgets);
    await t.tap(find.byKey(const ValueKey('statement_account_1')));
    await settlePrinting(t);
    expect(find.text('INV-B-2'), findsOneWidget);
  });

  testWidgets('a single account shows no switcher', (t) async {
    await pumpApp(
      t,
      ClientStatementResultsScreen(
        statements: [account('A', 2)],
        fromDate: DateTime(2026, 1, 1),
        toDate: DateTime(2026, 3, 31),
      ),
      registerDependencies: (g) =>
          registerPrinting(g, FakePort(), memoryPrefs()),
    );
    await settlePrinting(t);
    expect(
      find.byKey(const ValueKey('statement_account_switcher')),
      findsNothing,
    );
  });

  screenPrintChecks(
    'Account Statement',
    PrintableDocumentType.accountStatementReport,
    (auto) => ClientStatementResultsScreen(
      statements: [account('A', 2), account('B', 1)],
      fromDate: DateTime(2026, 1, 1),
      toDate: DateTime(2026, 3, 31),
      filters: filters,
      autoPrint: auto,
    ),
  );
}
