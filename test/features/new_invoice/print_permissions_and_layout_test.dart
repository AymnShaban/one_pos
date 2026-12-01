import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/features/stock_taking/presentation/widgets/barcode_scanner_view.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

import '../../helpers/pump_app.dart';

class _Printers implements PrinterDataSource {
  @override
  String? get connectedMac => null;
  @override
  Future<Either<Failure, List<BluetoothInfo>>> pairedDevices() async =>
      Right([BluetoothInfo(name: 'Thermal', macAdress: 'AA:BB')]);
  @override
  Future<Either<Failure, bool>> isBuiltInPrinterAvailable() async =>
      const Right(false);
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

Widget _scannerLauncher() => Scaffold(
  body: Builder(
    builder: (context) => Center(
      child: TextButton(
        onPressed: () => BarcodeScannerView.openWithPermission(
          context,
          onBarcodeScanned: (_) {},
        ),
        child: const Text('scan'),
      ),
    ),
  ),
);

Widget _sheet() => Scaffold(
  body: BlocProvider(
    create: (_) => PrinterBloc(dataSource: _Printers()),
    child: PrintReceiptSheet(invoice: _invoice()),
  ),
);

Future<void> _registerStore(GetIt getIt) async {
  final store = ReceiptTemplateStore(
    kv: InMemoryKeyValueStore(),
    companyKey: () => 'acme',
  );
  await store.save(
    ReceiptTemplate.defaultTemplate(width: ReceiptPaperWidth.mm80),
  );
  getIt.registerSingleton<ReceiptTemplateStore>(store);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() async {
    PermissionChannelStub.uninstall();
    await GetIt.I.reset();
  });

  group('PRN-017 camera', () {
    testWidgets('permanently denied → dialog → opens the app settings', (
      tester,
    ) async {
      final stub = PermissionChannelStub(4)..install();
      await pumpApp(tester, _scannerLauncher());
      await tester.tap(find.text('scan'));
      await tester.pumpAndSettle();

      expect(find.text('Permission required'), findsOneWidget);
      expect(
        find.textContaining('Camera access was permanently denied'),
        findsOneWidget,
      );
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();
      expect(stub.openSettingsCalls, 1);
      expect(
        find.text('Permission required'),
        findsNothing,
        reason: 'the dialog closes',
      );
    });

    testWidgets('"Not now" closes the dialog without opening settings', (
      tester,
    ) async {
      final stub = PermissionChannelStub(4)..install();
      await pumpApp(tester, _scannerLauncher(), locale: const Locale('ar'));
      await tester.tap(find.text('scan'));
      await tester.pumpAndSettle();
      expect(find.text('الإذن مطلوب'), findsOneWidget);
      await tester.tap(find.text('ليس الآن'));
      await tester.pumpAndSettle();
      expect(stub.openSettingsCalls, 0);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('a plain denial keeps the short warning, no settings dialog', (
      tester,
    ) async {
      PermissionChannelStub(0).install();
      await pumpApp(tester, _scannerLauncher());
      await tester.tap(find.text('scan'));
      await tester.pump();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });
  });

  group('PRN-023 Bluetooth', () {
    testWidgets('permanently denied in the print sheet → settings dialog', (
      tester,
    ) async {
      final stub = PermissionChannelStub(4)..install();
      await tester.runAsync(() => _registerStore(GetIt.I));
      await pumpApp(tester, _sheet());
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Bluetooth) access was permanently denied'),
        findsOneWidget,
      );
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();
      expect(stub.openSettingsCalls, 1);
    });
  });

  group('PRN-021 print sheet on a 640x360 landscape phone', () {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets(
        'no overflow and every action reachable (${locale.languageCode})',
        (tester) async {
          PermissionChannelStub(1).install();
          await tester.runAsync(() => _registerStore(GetIt.I));
          await pumpApp(
            tester,
            _sheet(),
            size: const Size(640, 360),
            locale: locale,
          );
          await tester.pumpAndSettle();
          expect(takeLayoutErrors(tester), isEmpty);

          final scrollable = find.byType(Scrollable).first;
          for (final icon in const [
            Icons.print,
            Icons.print_outlined,
            Icons.picture_as_pdf_outlined,
            Icons.share_outlined,
            Icons.download_outlined,
          ]) {
            final target = find.byIcon(icon);
            if (target.evaluate().isEmpty) continue;
            await tester.scrollUntilVisible(target, 80, scrollable: scrollable);
            expect(
              isFullyVisible(tester, target),
              isTrue,
              reason: '$icon must be reachable by scrolling',
            );
          }
          expect(takeLayoutErrors(tester), isEmpty);
        },
      );
    }
  });
}
