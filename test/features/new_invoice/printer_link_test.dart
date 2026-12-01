import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

class _Port implements BluetoothPrinterPort {
  bool linkUp = false;
  int disconnects = 0;
  final List<List<int>> writes = [];

  Duration writeDelay = Duration.zero;
  bool Function(int index) writeOk = (_) => true;

  @override
  Future<bool> get bluetoothEnabled async => true;
  @override
  Future<List<BluetoothInfo>> get pairedBluetooths async => const [];
  @override
  Future<bool> get connectionStatus async => linkUp;
  @override
  Future<bool> connect(String mac) async => linkUp = true;
  @override
  Future<bool> disconnect() async {
    disconnects++;
    linkUp = false;
    return true;
  }

  @override
  Future<bool> writeBytes(List<int> bytes) async {
    final index = writes.length;
    writes.add(bytes);
    if (writeDelay > Duration.zero) await Future<void>.delayed(writeDelay);
    return writeOk(index);
  }
}

String? _msg(Either<Failure, dynamic> r) =>
    r.fold((f) => f.message, (_) => null);

final _open = <PrinterDataSourceImpl>[];

PrinterDataSourceImpl _ds(_Port port) {
  final ds = PrinterDataSourceImpl(port: port, chunkPause: Duration.zero);
  _open.add(ds);
  return ds;
}

void _cleanup() {
  for (final ds in _open) {
    ds.dispose();
  }
  _open.clear();
}

void main() {
  group('PRN-008 chunked writes', () {
    testWidgets('a long job is sent in chunks, in order, nothing lost', (
      tester,
    ) async {
      final port = _Port();
      final ds = _ds(port);
      await ds.connect('AA');
      final bytes = List<int>.generate(10000, (i) => i % 256);
      late Either<Failure, bool> r;
      ds.writeBytes(bytes).then((v) => r = v);
      await tester.pump();
      expect(_msg(r), isNull);
      expect(port.writes.map((w) => w.length), [4096, 4096, 1808]);
      expect(port.writes.expand((w) => w).toList(), bytes);
      _cleanup();
    });

    test('the write deadline grows with the job size', () {
      final small = PrinterDataSourceImpl.writeTimeoutFor(1000);
      final big = PrinterDataSourceImpl.writeTimeoutFor(2000000);
      expect(small, greaterThanOrEqualTo(const Duration(seconds: 15)));
      expect(
        big,
        greaterThan(const Duration(seconds: 200)),
        reason: 'a 2 MB receipt must not be cut at 30 s',
      );
    });
  });

  group('PRN-024 / PRN-003 write timeout', () {
    testWidgets('a printer that answers after 35 s: timeout, disconnect, '
        '"may be partially printed", never a second write', (tester) async {
      final port = _Port()..writeDelay = const Duration(seconds: 35);
      final ds = _ds(port);
      await ds.connect('AA');
      Either<Failure, bool>? r;
      ds.writeBytes(List<int>.filled(100, 1)).then((v) => r = v);

      await tester.pump(const Duration(seconds: 14));
      expect(r, isNull, reason: 'still within the deadline');
      await tester.pump(const Duration(seconds: 2));
      expect(_msg(r!), 'printing.partial_print');
      expect(port.disconnects, 1, reason: 'the link is closed on timeout');
      expect(ds.connectedMac, isNull);

      await tester.pump(const Duration(seconds: 30));
      expect(port.writes.length, 1, reason: 'never written twice');
      _cleanup();
    });

    testWidgets('a refusal on the first chunk is a plain write failure', (
      tester,
    ) async {
      final port = _Port()..writeOk = (_) => false;
      final ds = _ds(port);
      await ds.connect('AA');
      late Either<Failure, bool> r;
      ds.writeBytes([1, 2, 3]).then((v) => r = v);
      await tester.pump();
      expect(_msg(r), 'printing.write_failed');
      expect(port.disconnects, 0);
      _cleanup();
    });

    testWidgets('a failure after some chunks were printed is a partial print', (
      tester,
    ) async {
      final port = _Port()..writeOk = (i) => i == 0;
      final ds = _ds(port);
      await ds.connect('AA');
      late Either<Failure, bool> r;
      ds.writeBytes(List<int>.filled(9000, 1)).then((v) => r = v);
      await tester.pump();
      expect(_msg(r), 'printing.partial_print');
      expect(port.writes.length, 2, reason: 'stops at the refused chunk');
      expect(port.disconnects, 1);
      _cleanup();
    });

    testWidgets('the bloc shows the partial message and reconnects next time', (
      tester,
    ) async {
      final port = _Port()..writeDelay = const Duration(seconds: 35);
      final bloc = PrinterBloc(dataSource: _ds(port));
      bloc.add(const PrintReceipt(mac: 'AA', bytes: [1, 2]));
      await tester.pump(const Duration(seconds: 16));
      await tester.pump();
      expect(bloc.state.printStatus, Status.failure);
      expect(bloc.state.errorMessage, 'printing.partial_print');
      expect(bloc.state.connectedMac, isNull);
      await tester.pump(const Duration(seconds: 30));
      unawaited(bloc.close());
      await tester.pump();
      _cleanup();
    });
  });

  group('PRN-004 link release', () {
    testWidgets('released after the idle period, not right after printing', (
      tester,
    ) async {
      final port = _Port();
      final ds = _ds(port);
      await ds.connect('AA');
      await ds.writeBytes([1]);
      await tester.pump(const Duration(minutes: 4));
      expect(port.disconnects, 0, reason: 'kept open while recently used');
      await tester.pump(const Duration(minutes: 2));
      expect(port.disconnects, 1);
      expect(ds.connectedMac, isNull);
      _cleanup();
    });

    testWidgets('a print resets the idle timer', (tester) async {
      final port = _Port();
      final ds = _ds(port);
      await ds.connect('AA');
      await tester.pump(const Duration(minutes: 4));
      await ds.writeBytes([1]);
      await tester.pump(const Duration(minutes: 4));
      expect(port.disconnects, 0);
      await tester.pump(const Duration(minutes: 2));
      expect(port.disconnects, 1);
      _cleanup();
    });

    testWidgets('app paused → released after the grace period; '
        'resumed in time → kept', (tester) async {
      final port = _Port();
      final ds = _ds(port);
      await ds.connect('AA');
      ds.handleLifecycle(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 5));
      ds.handleLifecycle(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 10));
      expect(port.disconnects, 0, reason: 'came back before the grace ended');

      ds.handleLifecycle(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 11));
      expect(port.disconnects, 1);
      _cleanup();
    });

    testWidgets('paused while printing: released only after the job ends', (
      tester,
    ) async {
      final port = _Port()..writeDelay = const Duration(seconds: 13);
      final ds = _ds(port);
      await ds.connect('AA');
      Either<Failure, bool>? r;
      ds.writeBytes([1, 2, 3]).then((v) => r = v);
      ds.handleLifecycle(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 11));
      expect(port.disconnects, 0, reason: 'never cut a running job');
      await tester.pump(const Duration(seconds: 3));
      expect(_msg(r!), isNull, reason: 'the job completed');
      await tester.pump();
      expect(port.disconnects, 1, reason: 'released right after the job');
      _cleanup();
    });
  });
}
