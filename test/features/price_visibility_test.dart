import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/core/permissions/permissions.dart';
import 'package:one_pos/features/invoices/invoices_imports.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';

import '../helpers/pump_app.dart';

// POS-009: users without `showPrice` must not see any amount on the invoice
// list or the invoice details screen. Each case also runs for a permitted
// user so a "masked" result can't pass merely because nothing rendered.

InvoiceDetailsModel _details() => InvoiceDetailsModel(
  invoiceId: 7,
  invoiceNo: 42,
  invoiceDate: DateTime(2026, 11, 20, 10, 30),
  invoiceTypeId: 1,
  customerName: 'Jane',
  totalValue: 123.45,
  totalDiscount: 6.5,
  finalValue: 116.95,
  currencySymbol: 'KWD',
  items: const [
    InvoiceDetailsItem(
      productArName: 'أرز',
      productEnName: 'Rice',
      quantity: 3,
      price: 41.15,
      discount: 6.5,
      totalValue: 123.45,
    ),
  ],
  payWays: const [],
);

class _Details implements NewInvoiceDataSource {
  @override
  Future<Either<Failure, InvoiceDetailsModel>> getInvoiceForEdit({
    required int invoiceId,
    required int invoiceNo,
  }) async => Right(_details());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

InvoiceModel _invoice() => InvoiceModel(
  invoiceId: '7',
  invoiceNumber: '42',
  customerName: 'Jane',
  dateTime: DateTime(2026, 11, 20, 10, 30),
  totalAmount: 987.65,
  remainingAmount: 321.09,
  productCount: 3,
  status: InvoiceStatus.pending,
);

void main() {
  tearDown(() async => GetIt.I.reset());

  group('guardedPrice', () {
    void register(TestUser user) =>
        GetIt.I.registerSingleton<PermissionService>(
          PermissionService(userReader: () => testUserModel(user)),
        );

    test('restricted user gets the mask', () {
      register(TestUser.restrictedNoPrices);
      expect(appCanSeePrices, isFalse);
      expect(guardedPrice('12.50'), kMaskedPrice);
    });

    test('showPrice and full access get the value', () {
      register(TestUser.restricted);
      expect(guardedPrice('12.50'), '12.50');
      GetIt.I.unregister<PermissionService>();
      register(TestUser.fullAccess);
      expect(guardedPrice('12.50'), '12.50');
    });
  });

  for (final user in [TestUser.fullAccess, TestUser.restrictedNoPrices]) {
    final visible = user == TestUser.fullAccess;
    final expectation = visible ? findsWidgets : findsNothing;

    testWidgets('invoice card amounts (${user.name})', (tester) async {
      await pumpApp(
        tester,
        Scaffold(
          body: InvoiceCard(
            invoice: _invoice(),
            onDelete: () {},
            onEdit: () {},
            onPrint: () {},
            onView: () {},
          ),
        ),
        user: user,
      );
      expect(find.textContaining('987.65'), expectation);
      expect(find.textContaining('321.09'), expectation);
      expect(
        find.textContaining(kMaskedPrice),
        visible ? findsNothing : findsNWidgets(2),
      );
    });

    testWidgets('invoice details totals and item prices (${user.name})', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const InvoiceDetailsScreen(invoiceId: 7, invoiceNo: 42),
        user: user,
        size: const Size(420, 1400),
        registerDependencies: (getIt) =>
            getIt.registerFactory<InvoiceDetailsBloc>(
              () => InvoiceDetailsBloc(dataSource: _Details()),
            ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rice'), findsOneWidget, reason: 'details loaded');
      for (final amount in ['123.45', '116.95', '41.15', '6.5']) {
        expect(find.textContaining(amount), expectation, reason: amount);
      }
      expect(
        find.textContaining(kMaskedPrice),
        visible ? findsNothing : findsWidgets,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
