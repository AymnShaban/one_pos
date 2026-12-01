import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart';
import 'package:one_pos/features/entries/entries_imports.dart';
import 'package:one_pos/features/main_reports/shared/branches/branches_import.dart'
    show BranchesBloc;
import 'package:one_pos/features/entries/presentation/printing/voucher_document.dart';
import 'package:one_pos/features/entries/presentation/printing/voucher_print_job.dart';
import 'package:one_pos/features/entries/presentation/widgets/voucher_success_dialog.dart';

import '../../helpers/pump_app.dart';
import 'document_print_fakes.dart';
import 'report_print_test_kit.dart';

class _Entries extends Fake implements EntriesDataSource {}

class _Lookups extends Fake implements ReportsLookupDataSource {}

PostEntryRequestModel request({bool receipt = true, double amount = 1250.5}) =>
    PostEntryRequestModel(
      voucherType: 3,
      creationDateTime: DateTime(2026, 11, 26, 10).toIso8601String(),
      cashAcId: 9,
      voucherValue: amount,
      currencyId: 1,
      currencyRate: 1,
      branchId: 1,
      checkNumber: 'CHK-77',
      notes: 'دفعة من حساب العميل عن فواتير شهر نوفمبر',
      receivedFrom: 'أحمد علي',
      entryNature: 'سند قبض نقدي',
      voucherAccounts: [
        VoucherAccountRequestModel(
          acId: 5,
          debit: receipt ? 0 : amount,
          credit: receipt ? amount : 0,
          currencyId: 1,
          currencyRate: 1,
          acNameAr: 'مؤسسة النور للتجارة',
          acNameEn: 'مؤسسة النور للتجارة',
        ),
      ],
    );

VoucherDocumentData data({bool receipt = true, double amount = 1250.5}) =>
    VoucherDocumentData(
      isReceipt: receipt,
      number: '4512',
      date: '26-11-2026',
      amount: formatNumber(amount, decimals: 3),
      notes: 'ملاحظة',
      details: const [
        DocumentFilterEntry(label: 'Account', value: 'مؤسسة النور للتجارة'),
      ],
    );

Widget scoped(Widget child) => MultiBlocProvider(
  providers: [
    BlocProvider(create: (_) => EntriesBloc(dataSource: _Entries())),
    BlocProvider(create: (_) => FillAccountsBloc(dataSource: _Entries())),
    BlocProvider(create: (_) => BranchesBloc(dataSource: _Lookups())),
    BlocProvider(create: (_) => CurrenciesBloc(dataSource: _Lookups())),
  ],
  child: child,
);

void main() {
  testWidgets('saved request maps to the voucher document', (t) async {
    VoucherDocumentData? receipt;
    VoucherDocumentData? payment;
    await pumpApp(
      t,
      scoped(
        Builder(
          builder: (c) {
            final res = PostEntryResponseModel(
              success: true,
              message: '',
              entryNumber: 4512,
            );
            receipt = VoucherPrintJob.fromSaved(
              c,
              request: request(),
              response: res,
            );
            payment = VoucherPrintJob.fromSaved(
              c,
              request: request(receipt: false),
              response: res,
            );
            return const SizedBox();
          },
        ),
      ),
    );
    expect(receipt!.isReceipt, isTrue);
    expect(payment!.isReceipt, isFalse);
    expect(receipt!.number, '4512');
    expect(receipt!.amount, '1,250.500');
    expect(receipt!.date, '26-11-2026');
    final values = receipt!.details.map((d) => d.value).toList();
    expect(
      values,
      containsAll([
        'سند قبض نقدي',
        'مؤسسة النور للتجارة',
        'CHK-77',
        'أحمد علي',
      ]),
    );
    expect(
      VoucherPrintJob.build(kitContext(ReceiptPaperWidth.mm80), payment!).type,
      PrintableDocumentType.paymentVoucher,
    );
  });

  test('missing request yields no document', () {
    expect(data().titleKey, 'receipt_vouchers');
    expect(data(receipt: false).titleKey, 'payment_vouchers');
  });

  layoutMatrix(
    'receipt voucher',
    (doc) => VoucherPrintJob.build(doc, data(amount: 987654321987.125)),
    expectText: '987,654,321,987.125',
  );

  group('success dialog printing', () {
    late FakePort port;
    late DocumentPrintPrefs prefs;

    setUp(() {
      port = FakePort();
      prefs = memoryPrefs();
    });

    Future<void> open(WidgetTester t, {bool receipt = true}) async {
      await pumpApp(
        t,
        Scaffold(
          body: VoucherSuccessDialog(
            response: PostEntryResponseModel(
              success: true,
              message: '',
              entryNumber: 4512,
            ),
            onDone: () {},
            document: data(receipt: receipt),
          ),
        ),
        registerDependencies: (g) => registerPrinting(g, port, prefs),
      );
      await settlePrinting(t);
    }

    testWidgets('offers print and share after saving', (t) async {
      await open(t);
      expect(takeLayoutErrors(t), isEmpty);
      expect(
        find.byKey(const ValueKey('document_print_action')),
        findsOneWidget,
      );
      expect(port.thermalMacs, isEmpty);
    });

    testWidgets('auto print for receipt vouchers prints once', (t) async {
      await prefs.setAutoPrint(PrintableDocumentType.receiptVoucher, true);
      await prefs.setTarget(const DocumentPrinterTarget.builtIn());
      await open(t);
      await settlePrinting(t);
      expect(port.thermalMacs, ['BUILT_IN']);
    });

    testWidgets('receipt setting does not auto print payment vouchers', (
      t,
    ) async {
      await prefs.setAutoPrint(PrintableDocumentType.receiptVoucher, true);
      await prefs.setTarget(const DocumentPrinterTarget.builtIn());
      await open(t, receipt: false);
      expect(port.thermalMacs, isEmpty);
    });

    testWidgets('share produces one PDF', (t) async {
      await open(t);
      await t.tap(find.byKey(const ValueKey('document_share_action')));
      await settlePrinting(t);
      expect(port.shares, 1);
    });
  });
}
