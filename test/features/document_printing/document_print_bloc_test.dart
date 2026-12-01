import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/bloc/paginated_bloc/paginated_bloc.dart'
    show Status;
import 'package:one_pos/features/document_printing/document_printing_imports.dart';

import 'document_print_fakes.dart';

void main() {
  late FakePort port;
  late FakeAccess access;
  late DocumentPrintPrefs prefs;
  late DocumentPrintBloc bloc;
  late FakeRasterizer raster;

  setUp(() {
    port = FakePort();
    access = FakeAccess();
    prefs = memoryPrefs();
    raster = FakeRasterizer();
    bloc = DocumentPrintBloc(port: port, prefs: prefs, access: access);
  });

  tearDown(() => bloc.close());

  const bt = DocumentPrinterTarget.bluetooth(mac: 'AA:BB', name: 'P1');

  DocumentPrintRequested print0(
    DocumentPrinterTarget target, {
    ReceiptPaperWidth paper = ReceiptPaperWidth.mm80,
  }) => DocumentPrintRequested(
    job: testJob(paper: paper),
    rasterizer: raster,
    target: target,
  );

  group('manual actions', () {
    test('share renders once and opens the share sheet', () async {
      bloc.add(DocumentShareRequested(job: testJob(), rasterizer: raster));
      await pumpEventQueue();
      expect(port.shares, 1);
      expect(bloc.state.status, Status.success);
      expect(bloc.state.action, DocumentPrintAction.share);
    });

    test('thermal print sends ESC/POS to the chosen printer', () async {
      bloc.add(print0(bt));
      await pumpEventQueue();
      expect(port.thermalMacs, ['AA:BB']);
      expect(bloc.state.status, Status.success);
      expect(prefs.target, bt);
    });

    test('built-in printer uses the built-in address', () async {
      bloc.add(print0(const DocumentPrinterTarget.builtIn()));
      await pumpEventQueue();
      expect(port.thermalMacs.single, 'BUILT_IN');
    });

    test('system print on A4 never uses the thermal path', () async {
      bloc.add(
        print0(
          const DocumentPrinterTarget.system(),
          paper: ReceiptPaperWidth.a4,
        ),
      );
      await pumpEventQueue();
      expect(port.systemPrints, 1);
      expect(port.thermalMacs, isEmpty);
    });

    test('thermal print on A4 paper is refused', () async {
      bloc.add(print0(bt, paper: ReceiptPaperWidth.a4));
      await pumpEventQueue();
      expect(port.thermalMacs, isEmpty);
      expect(bloc.state.errorKey, DocumentPrintBloc.thermalNeedsRollKey);
    });

    test('cancelled system dialog is not reported as failure', () async {
      port.systemResult = false;
      bloc.add(print0(const DocumentPrinterTarget.system()));
      await pumpEventQueue();
      expect(bloc.state.status, Status.initial);
      expect(prefs.target, isNull);
    });

    test('save reports success and a cancelled picker is silent', () async {
      bloc.add(DocumentSaveRequested(job: testJob(), rasterizer: raster));
      await pumpEventQueue();
      expect(bloc.state.status, Status.success);
      port.saveResult = false;
      bloc.add(DocumentSaveRequested(job: testJob(), rasterizer: raster));
      await pumpEventQueue();
      expect(bloc.state.status, Status.initial);
    });

    test('preview exposes the generated PDF', () async {
      bloc.add(DocumentPreviewRequested(job: testJob(), rasterizer: raster));
      await pumpEventQueue();
      expect(bloc.state.preview, isNotNull);
    });
  });

  group('failures and retry', () {
    test('printer unavailable surfaces the printer message', () async {
      port.thermalError = 'Could not connect';
      bloc.add(print0(bt));
      await pumpEventQueue();
      expect(bloc.state.status, Status.failure);
      expect(bloc.state.error, 'Could not connect');
      expect(bloc.state.canRetry, isTrue);
      expect(prefs.target, isNull);
    });

    test('retry after failure prints exactly once more', () async {
      port.thermalError = 'offline';
      bloc.add(print0(bt));
      await pumpEventQueue();
      port.thermalError = null;
      bloc.add(const DocumentRetryRequested());
      await pumpEventQueue();
      expect(port.thermalMacs.length, 2);
      expect(bloc.state.status, Status.success);
    });

    test('retry is ignored when nothing failed', () async {
      bloc.add(print0(bt));
      await pumpEventQueue();
      bloc.add(const DocumentRetryRequested());
      await pumpEventQueue();
      expect(port.thermalMacs.length, 1);
    });

    test('render failure is retryable', () async {
      raster.fail = true;
      bloc.add(print0(bt));
      await pumpEventQueue();
      expect(bloc.state.errorKey, DocumentPrintBloc.renderFailedKey);
      expect(port.thermalMacs, isEmpty);
    });

    test('ESC/POS encoding failure does not print', () async {
      port.escPosNull = true;
      bloc.add(print0(bt));
      await pumpEventQueue();
      expect(port.thermalMacs, isEmpty);
      expect(bloc.state.status, Status.failure);
    });

    test('denied Bluetooth permission blocks thermal printing', () async {
      access.result = BluetoothAccess.permanentlyDenied;
      bloc.add(print0(bt));
      await pumpEventQueue();
      expect(port.thermalMacs, isEmpty);
      expect(bloc.state.permissionBlocked, isTrue);
    });
  });

  group('duplicate protection', () {
    test('a second tap while printing is dropped', () async {
      port.thermalGate = Completer<void>();
      bloc
        ..add(print0(bt))
        ..add(print0(bt));
      await pumpEventQueue();
      port.thermalGate!.complete();
      await pumpEventQueue();
      expect(port.thermalMacs.length, 1);
      expect(access.calls, 1);
    });
  });

  group('automatic printing', () {
    DocumentAutoPrintRequested auto({
      bool isEmpty = false,
      ReceiptPaperWidth paper = ReceiptPaperWidth.mm80,
    }) => DocumentAutoPrintRequested(
      job: testJob(isEmpty: isEmpty, paper: paper),
      rasterizer: raster,
    );

    test('disabled: never prints', () async {
      await prefs.setTarget(bt);
      bloc.add(auto());
      await pumpEventQueue();
      expect(port.thermalMacs, isEmpty);
      expect(raster.calls, 0);
    });

    test('enabled with a remembered printer prints once', () async {
      await prefs.setAutoPrint(
        PrintableDocumentType.vouchersMovementReport,
        true,
      );
      await prefs.setTarget(bt);
      bloc
        ..add(auto())
        ..add(auto());
      await pumpEventQueue();
      expect(port.thermalMacs, ['AA:BB']);
      expect(bloc.state.action, DocumentPrintAction.autoPrint);
    });

    test('enabled without a printer asks the user to choose', () async {
      await prefs.setAutoPrint(
        PrintableDocumentType.vouchersMovementReport,
        true,
      );
      bloc.add(auto());
      await pumpEventQueue();
      expect(bloc.state.needsPrinterChoice, isTrue);
      expect(raster.calls, 0);
    });

    test('empty results are not printed automatically', () async {
      await prefs.setAutoPrint(
        PrintableDocumentType.vouchersMovementReport,
        true,
      );
      await prefs.setTarget(bt);
      bloc.add(auto(isEmpty: true));
      await pumpEventQueue();
      expect(port.thermalMacs, isEmpty);
    });

    test(
      'A4 paper with a thermal printer falls back to system print',
      () async {
        await prefs.setAutoPrint(
          PrintableDocumentType.vouchersMovementReport,
          true,
        );
        await prefs.setTarget(bt);
        bloc.add(auto(paper: ReceiptPaperWidth.a4));
        await pumpEventQueue();
        expect(port.systemPrints, 1);
        expect(port.thermalMacs, isEmpty);
      },
    );

    test('failed auto print can be retried manually', () async {
      await prefs.setAutoPrint(
        PrintableDocumentType.vouchersMovementReport,
        true,
      );
      await prefs.setTarget(bt);
      port.thermalError = 'paper out';
      bloc.add(auto());
      await pumpEventQueue();
      port.thermalError = null;
      bloc.add(const DocumentRetryRequested());
      await pumpEventQueue();
      expect(port.thermalMacs.length, 2);
      expect(bloc.state.status, Status.success);
    });
  });
}
