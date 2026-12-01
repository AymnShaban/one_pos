import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/features/document_printing/document_printing_imports.dart';
import 'package:one_pos/features/main_reports/receipts_and_payments_movement_report/receipts_and_payments_movement_report_import.dart'
    hide Either, Left, Right, Failure, ServerFailure;
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart'
    show PrinterBloc, PrinterDataSource;
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

import '../../helpers/pump_app.dart';
import 'document_print_fakes.dart';
import 'vouchers_movement_document_test.dart' show voucherItem, filters;

EtMovementReportResponseModel report(int count) =>
    EtMovementReportResponseModel(
      data: List.generate(
        count,
        (i) => voucherItem(i, balance: 987654321.5 + i),
      ),
      totalReceipt: 150.0 * count,
      totalPayment: 0,
    );

class _NoPrinter implements PrinterDataSource {
  @override
  String? get connectedMac => null;
  @override
  Future<Either<Failure, List<BluetoothInfo>>> pairedDevices() async =>
      const Right([]);
  @override
  Future<Either<Failure, bool>> isBluetoothEnabled() async => const Right(true);
  @override
  Future<Either<Failure, bool>> isConnected() async => const Right(false);
  @override
  Future<Either<Failure, bool>> connect(String mac) async => const Right(true);
  @override
  Future<Either<Failure, bool>> disconnect() async => const Right(true);
  @override
  Future<Either<Failure, bool>> writeBytes(List<int> bytes) async =>
      const Right(true);
  @override
  Future<Either<Failure, bool>> isBuiltInPrinterAvailable() async =>
      const Right(false);
  @override
  Future<Either<Failure, bool>> connectBuiltIn() async => const Right(false);
  @override
  Future<Either<Failure, bool>> disconnectBuiltIn() async => const Right(true);
  @override
  Future<Either<Failure, bool>> writeBytesBuiltIn(List<int> bytes) async =>
      const Right(true);
}

void main() {
  late FakePort port;
  late DocumentPrintPrefs prefs;

  void register(GetIt getIt) {
    if (getIt.isRegistered<ReceiptTemplateStore>()) {
      getIt.unregister<ReceiptTemplateStore>();
    }
    if (getIt.isRegistered<DocumentPrintBloc>()) {
      getIt.unregister<DocumentPrintBloc>();
    }
    if (getIt.isRegistered<DocumentPrintPrefs>()) {
      getIt.unregister<DocumentPrintPrefs>();
    }
    if (getIt.isRegistered<BluetoothAccessGate>()) {
      getIt.unregister<BluetoothAccessGate>();
    }
    if (getIt.isRegistered<PrinterBloc>()) getIt.unregister<PrinterBloc>();
    final store = ReceiptTemplateStore(
      kv: InMemoryKeyValueStore(),
      companyKey: () => 'acme',
    )..saveCompany(const CompanyReceiptConfig(name: 'ACME'));
    getIt
      ..registerSingleton<ReceiptTemplateStore>(store)
      ..registerSingleton<DocumentPrintPrefs>(prefs)
      ..registerSingleton<BluetoothAccessGate>(FakeAccess())
      ..registerFactory<PrinterBloc>(
        () => PrinterBloc(dataSource: _NoPrinter()),
      )
      ..registerFactory<DocumentPrintBloc>(
        () => DocumentPrintBloc(
          port: port,
          prefs: prefs,
          access: getIt<BluetoothAccessGate>(),
        ),
      );
  }

  setUp(() {
    port = FakePort();
    prefs = memoryPrefs();
  });

  Future<void> open(
    WidgetTester tester, {
    required bool autoPrint,
    int count = 3,
  }) => pumpApp(
    tester,
    ReceiptsAndPaymentsMovementReportResultsScreen(
      reportData: report(count),
      filters: filters,
      autoPrint: autoPrint,
    ),
    registerDependencies: register,
  );

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('results AppBar shows share and print actions', (tester) async {
    await open(tester, autoPrint: false);
    expect(takeLayoutErrors(tester), isEmpty);
    expect(find.text(filters.period), findsOneWidget);
    expect(find.byKey(const ValueKey('document_share_action')), findsOneWidget);
    expect(find.byKey(const ValueKey('document_print_action')), findsOneWidget);
  });

  testWidgets('automatic printing disabled: opening results never prints', (
    tester,
  ) async {
    await prefs.setTarget(const DocumentPrinterTarget.bluetooth(mac: 'AA'));
    await open(tester, autoPrint: true);
    await settle(tester);
    expect(port.thermalMacs, isEmpty);
  });

  testWidgets('automatic printing enabled: prints once after generation', (
    tester,
  ) async {
    await prefs.setAutoPrint(
      PrintableDocumentType.vouchersMovementReport,
      true,
    );
    await prefs.setTarget(const DocumentPrinterTarget.bluetooth(mac: 'AA'));
    await open(tester, autoPrint: true);
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(port.thermalMacs, ['AA']);
  });

  testWidgets('re-opened results without generation do not auto print', (
    tester,
  ) async {
    await prefs.setAutoPrint(
      PrintableDocumentType.vouchersMovementReport,
      true,
    );
    await prefs.setTarget(const DocumentPrinterTarget.bluetooth(mac: 'AA'));
    await open(tester, autoPrint: false);
    await settle(tester);
    expect(port.thermalMacs, isEmpty);
  });

  testWidgets('share generates the PDF and opens the share sheet', (
    tester,
  ) async {
    await open(tester, autoPrint: false);
    await tester.tap(find.byKey(const ValueKey('document_share_action')));
    await settle(tester);
    expect(port.pdfs, 1);
    expect(port.shares, 1);
  });

  testWidgets('print action opens the print sheet', (tester) async {
    await open(tester, autoPrint: false);
    await tester.tap(find.byKey(const ValueKey('document_print_action')));
    await settle(tester);
    expect(find.byKey(const ValueKey('document_print_system')), findsOneWidget);
    expect(find.byKey(const ValueKey('document_print_share')), findsOneWidget);
  });

  testWidgets('empty results still offer share and print', (tester) async {
    await open(tester, autoPrint: true, count: 0);
    await settle(tester);
    expect(find.byKey(const ValueKey('document_share_action')), findsOneWidget);
    expect(port.thermalMacs, isEmpty);
  });

  Future<void> openSheet(WidgetTester tester) async {
    await open(tester, autoPrint: false);
    await tester.tap(find.byKey(const ValueKey('document_print_action')));
    await settle(tester);
  }

  testWidgets('sheet system print prints once and closes', (tester) async {
    await openSheet(tester);
    await tester.tap(find.byKey(const ValueKey('document_print_system')));
    await tester.tap(
      find.byKey(const ValueKey('document_print_system')),
      warnIfMissed: false,
    );
    await settle(tester);
    expect(port.systemPrints, 1);
    expect(find.byKey(const ValueKey('document_print_system')), findsNothing);
    expect(prefs.target, const DocumentPrinterTarget.system());
  });

  testWidgets('sheet share and save produce the PDF', (tester) async {
    await openSheet(tester);
    await tester.tap(find.byKey(const ValueKey('document_print_share')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('document_print_save')));
    await settle(tester);
    expect(port.shares, 1);
    expect(port.saves, 1);
  });

  testWidgets('sheet preview opens the preview screen', (tester) async {
    await openSheet(tester);
    await tester.tap(find.byKey(const ValueKey('document_print_preview')));
    await settle(tester);
    expect(find.byType(DocumentPreviewScreen), findsOneWidget);
  });

  testWidgets('sheet failure shows retry and retry prints again', (
    tester,
  ) async {
    port.systemResult = true;
    port.thermalError = null;
    await openSheet(tester);
    port.systemPrintError = true;
    await tester.tap(find.byKey(const ValueKey('document_print_system')));
    await settle(tester);
    expect(find.byKey(const ValueKey('document_print_error')), findsOneWidget);
    port.systemPrintError = false;
    await tester.tap(find.byKey(const ValueKey('document_print_retry')));
    await settle(tester);
    expect(port.systemPrints, 2);
  });
}
