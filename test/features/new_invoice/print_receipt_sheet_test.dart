import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePrinterDataSource implements PrinterDataSource {
  @override
  String? get connectedMac => null;

  @override
  Future<Either<Failure, List<BluetoothInfo>>> pairedDevices() async =>
      Right([BluetoothInfo(name: 'Thermal', macAdress: 'AA:BB')]);
  @override
  Future<Either<Failure, bool>> isBuiltInPrinterAvailable() async =>
      const Right(true);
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
  Future<Either<Failure, bool>> connectBuiltIn() async => const Right(true);
  @override
  Future<Either<Failure, bool>> disconnectBuiltIn() async => const Right(true);
  @override
  Future<Either<Failure, bool>> writeBytesBuiltIn(List<int> bytes) async =>
      const Right(true);
}

InvoiceDetailsModel _invoice() => InvoiceDetailsModel(
  invoiceId: 1,
  invoiceNo: 42,
  invoiceDate: DateTime(2026, 11, 20),
  invoiceTypeId: 1,
  totalValue: 5,
  finalValue: 5,
  currencySymbol: 'KWD',
  items: const [],
  payWays: const [],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter.baseflow.com/permissions/methods'),
          (call) async {
            if (call.method == 'requestPermissions') {
              final requested = (call.arguments as List).cast<int>();
              return {for (final p in requested) p: 1};
            }
            if (call.method == 'checkPermissionStatus') return 1;
            return null;
          },
        );
  });
  tearDown(() => GetIt.I.reset());

  Future<void> pumpSheet(WidgetTester tester, ReceiptPaperWidth saved) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final store = ReceiptTemplateStore(
      kv: InMemoryKeyValueStore(),
      companyKey: () => 'acme',
    );
    await store.save(ReceiptTemplate.defaultTemplate(width: saved));
    GetIt.I.registerSingleton<ReceiptTemplateStore>(store);

    await tester.runAsync(() async {
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('ar')],
          path: 'assets/translation',
          fallbackLocale: const Locale('en'),
          startLocale: const Locale('en'),
          child: ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (context, _) => MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: Scaffold(
                body: BlocProvider(
                  create: (_) =>
                      PrinterBloc(dataSource: _FakePrinterDataSource()),
                  child: PrintReceiptSheet(invoice: _invoice()),
                ),
              ),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
  }

  for (final (paper, label) in [
    (ReceiptPaperWidth.mm58, '58 mm'),
    (ReceiptPaperWidth.mm80, '80 mm'),
  ]) {
    testWidgets('${paper.name}: shows the designer paper; thermal enabled', (
      tester,
    ) async {
      await pumpSheet(tester, paper);
      expect(find.text('$label — set in the Invoice Designer'), findsOneWidget);
      expect(find.text('72 mm'), findsNothing);
      expect(find.text('Bluetooth Print'), findsOneWidget);
      expect(find.text('Thermal'), findsOneWidget);
      expect(find.byKey(const ValueKey('print_sheet_pdf')), findsOneWidget);
      expect(find.byKey(const ValueKey('print_sheet_preview')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('A4: PDF/preview only; thermal destinations are hidden', (
    tester,
  ) async {
    await pumpSheet(tester, ReceiptPaperWidth.a4);
    expect(find.text('A4 — set in the Invoice Designer'), findsOneWidget);
    expect(find.textContaining('This layout uses A4 paper'), findsOneWidget);
    expect(find.text('Bluetooth Print'), findsNothing);
    expect(find.text('Thermal'), findsNothing);
    expect(find.byKey(const ValueKey('print_sheet_pdf')), findsOneWidget);
    expect(find.byKey(const ValueKey('print_sheet_preview')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
