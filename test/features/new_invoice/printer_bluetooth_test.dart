import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

class _FakePort implements BluetoothPrinterPort {
  bool enabled = true;
  bool linkUp = false;
  bool writeOk = true;
  Object? pairedError;
  List<BluetoothInfo> paired = [];
  final List<String> connects = [];
  final List<List<int>> writes = [];

  @override
  Future<bool> get bluetoothEnabled async => enabled;
  @override
  Future<List<BluetoothInfo>> get pairedBluetooths async {
    if (pairedError != null) throw pairedError!;
    return paired;
  }

  @override
  Future<bool> get connectionStatus async => linkUp;
  @override
  Future<bool> connect(String mac) async {
    connects.add(mac);
    linkUp = true;
    return true;
  }

  @override
  Future<bool> disconnect() async {
    linkUp = false;
    return true;
  }

  @override
  Future<bool> writeBytes(List<int> bytes) async {
    writes.add(bytes);
    if (!writeOk) linkUp = false;
    return writeOk;
  }
}

BluetoothInfo _dev(String name, String mac) =>
    BluetoothInfo(name: name, macAdress: mac);

bool? _val(Either<Failure, bool> r) => r.fold((_) => null, (v) => v);

String? _msg(Either<Failure, dynamic> r) =>
    r.fold((f) => f.message, (_) => null);

void main() {
  group('PrinterDataSourceImpl', () {
    test('Bluetooth off → clear message, no device list, no connect', () async {
      final port = _FakePort()..enabled = false;
      final ds = PrinterDataSourceImpl(port: port);
      expect(_msg(await ds.pairedDevices()), 'printing.bluetooth_off');
      expect(_msg(await ds.connect('AA')), 'printing.bluetooth_off');
      expect(port.connects, isEmpty);
    });

    test('a platform error is never shown raw', () async {
      final port = _FakePort()
        ..pairedError = Exception('SecurityException: Need BLUETOOTH_CONNECT');
      final ds = PrinterDataSourceImpl(port: port);
      expect(_msg(await ds.pairedDevices()), 'printing.no_bluetooth');
    });

    test('PRN-001 built-in detection never writes to a printer and ignores '
        'an ordinary connected printer', () async {
      final port = _FakePort()
        ..linkUp = true
        ..paired = [_dev('MPT-II', '11:11')];
      final ds = PrinterDataSourceImpl(port: port);
      expect(_val(await ds.isBuiltInPrinterAvailable()), false);
      expect(port.writes, isEmpty);
      expect(
        _msg(await ds.connect(PrinterDataSourceImpl.BUILT_IN_PRINTER_MAC)),
        'printing.built_in_unavailable',
      );
      expect(port.connects, isEmpty);
    });

    test('built-in printer exposed as a paired virtual device is really '
        'connected by its address', () async {
      final port = _FakePort()
        ..paired = [_dev('MPT-II', '11:11'), _dev('InnerPrinter', '00:11:22')];
      final ds = PrinterDataSourceImpl(port: port);
      expect(_val(await ds.isBuiltInPrinterAvailable()), true);
      expect(
        _val(await ds.connect(PrinterDataSourceImpl.BUILT_IN_PRINTER_MAC)),
        true,
      );
      expect(port.connects, ['00:11:22']);
    });
  });

  group('PrinterBloc over the real data source', () {
    test('built-in "available" is not reported as connected', () async {
      final port = _FakePort()..paired = [_dev('InnerPrinter', '00:11:22')];
      final bloc = PrinterBloc(dataSource: PrinterDataSourceImpl(port: port));
      bloc.add(const CheckBuiltInPrinter());
      final s = await bloc.stream.first;
      expect(s.isBuiltInPrinter, isTrue);
      expect(s.isBuiltInConnected, isFalse);
      expect(s.connectedMac, isNull);
      await bloc.close();
    });

    test('printing to the built-in printer connects to IT, not to the '
        'external printer that happens to be open', () async {
      final port = _FakePort()
        ..paired = [_dev('MPT-II', '11:11'), _dev('InnerPrinter', '00:11:22')];
      final bloc = PrinterBloc(dataSource: PrinterDataSourceImpl(port: port));
      bloc.add(const PrintReceipt(mac: '11:11', bytes: [1]));
      await bloc.stream.firstWhere((s) => s.printStatus == Status.success);
      bloc.add(const CheckBuiltInPrinter());
      await bloc.stream.firstWhere((s) => s.isBuiltInPrinter);
      bloc.add(
        const PrintReceipt(
          mac: PrinterDataSourceImpl.BUILT_IN_PRINTER_MAC,
          bytes: [2],
        ),
      );
      await bloc.stream.firstWhere(
        (s) =>
            s.printStatus == Status.success &&
            s.connectedMac == PrinterDataSourceImpl.BUILT_IN_PRINTER_MAC,
      );
      expect(port.connects, ['11:11', '00:11:22']);
      await bloc.close();
    });

    test('a failed write on a dropped link forgets the connection, no retry, '
        'and the next print reconnects', () async {
      final port = _FakePort()..writeOk = false;
      final bloc = PrinterBloc(dataSource: PrinterDataSourceImpl(port: port));
      bloc.add(const PrintReceipt(mac: 'AA', bytes: [1]));
      final failed = await bloc.stream.firstWhere(
        (s) => s.printStatus == Status.failure,
      );
      expect(failed.errorMessage, 'printing.write_failed');
      expect(failed.connectedMac, isNull);
      expect(port.writes.length, 1, reason: 'never retried automatically');

      port.writeOk = true;
      bloc.add(const PrintReceipt(mac: 'AA', bytes: [1]));
      await bloc.stream.firstWhere((s) => s.printStatus == Status.success);
      expect(port.connects, ['AA', 'AA']);
      await bloc.close();
    });

    test('permission refused shows the permission message', () async {
      final bloc = PrinterBloc(
        dataSource: PrinterDataSourceImpl(port: _FakePort()),
      );
      bloc.add(const PrinterPermissionDenied());
      final s = await bloc.stream.first;
      expect(s.devicesStatus, Status.failure);
      expect(s.errorMessage, 'printing.permission_denied');
      await bloc.close();
    });

    test('PRN-004 a new sheet (new bloc) reuses the live link to the same '
        'printer instead of reconnecting', () async {
      final port = _FakePort();
      final ds = PrinterDataSourceImpl(port: port);
      final first = PrinterBloc(dataSource: ds);
      first.add(const PrintReceipt(mac: 'AA', bytes: [1]));
      await first.stream.firstWhere((s) => s.printStatus == Status.success);
      await first.close();

      final second = PrinterBloc(dataSource: ds);
      second.add(const PrintReceipt(mac: 'AA', bytes: [2]));
      await second.stream.firstWhere((s) => s.printStatus == Status.success);
      expect(port.connects, ['AA'], reason: 'connected once');
      expect(port.writes.length, 2);

      second.add(const PrintReceipt(mac: 'BB', bytes: [3]));
      await second.stream.firstWhere(
        (s) => s.printStatus == Status.success && s.connectedMac == 'BB',
      );
      expect(port.connects, ['AA', 'BB'], reason: 'other printer → connect');
      await second.close();
    });
  });
}
