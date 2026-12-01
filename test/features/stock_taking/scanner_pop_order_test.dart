import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:one_pos/features/stock_taking/presentation/widgets/barcode_scanner_view.dart';

import '../../helpers/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.steenbakker.mobile_scanner/scanner/method'),
          (_) async => null,
        );
  });
  tearDown(() async {
    PermissionChannelStub.uninstall();
    await GetIt.I.reset();
  });

  testWidgets(
    'scan → scanner closes first, then the callback\'s dialog stays open; '
    'a second detection is ignored',
    (tester) async {
      PermissionChannelStub(1).install();
      final scanned = <String>[];
      await pumpApp(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => BarcodeScannerView.openWithPermission(
                context,
                onBarcodeScanned: (code) {
                  scanned.add(code);
                  showDialog<void>(
                    context: context,
                    builder: (_) => AlertDialog(content: Text('found $code')),
                  );
                },
              ),
              child: const Text('scan'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('scan'));
      await tester.pumpAndSettle();
      expect(find.byType(BarcodeScannerView), findsOneWidget);

      final scanner = tester.widget<MobileScanner>(find.byType(MobileScanner));
      const capture = BarcodeCapture(barcodes: [Barcode(rawValue: '6281')]);
      scanner.onDetect!(capture);
      scanner.onDetect!(capture);
      await tester.pumpAndSettle();

      expect(scanned, ['6281'], reason: 'handled once');
      expect(
        find.byType(BarcodeScannerView),
        findsNothing,
        reason: 'the scanner route was the one popped',
      );
      expect(
        find.text('found 6281'),
        findsOneWidget,
        reason: 'the callback dialog was not popped by the scanner',
      );
      expect(find.text('scan'), findsOneWidget);
    },
  );

  testWidgets('a double tap asks for the camera once and opens one scanner', (
    tester,
  ) async {
    final stub = PermissionChannelStub(1)..install();
    await pumpApp(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => BarcodeScannerView.openWithPermission(
              context,
              onBarcodeScanned: (_) {},
            ),
            child: const Text('scan'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('scan'));
    await tester.tap(find.text('scan'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(stub.requestCalls, 1);
    expect(find.byType(BarcodeScannerView), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(BarcodeScannerView), findsNothing);
    await tester.tap(find.text('scan'));
    await tester.pumpAndSettle();
    expect(find.byType(BarcodeScannerView), findsOneWidget);
    expect(stub.requestCalls, 2);
  });
}
