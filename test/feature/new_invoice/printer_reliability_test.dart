// PRN-003 / PRN-005 / PRN-012 / PRN-013 — the REAL PrinterBloc and
// PrinterDataSourceImpl.guarded with a fake data source (no hardware).

import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/helper/helper.dart';
import 'package:one_pos/feature/main/new_invoice/new_invoice_imports.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

class _FakePrinter implements PrinterDataSource {
  int writes = 0;
  Completer<Either<Failure, bool>>? writeGate;
  Either<Failure, List<BluetoothInfo>> devices =
      Left(ServerFailure(message: 'bluetooth permission denied'));

  @override
  Future<Either<Failure, List<BluetoothInfo>>> pairedDevices() async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return devices;
  }

  @override
  Future<Either<Failure, bool>> isBuiltInPrinterAvailable() async =>
      const Right(true);

  @override
  Future<Either<Failure, bool>> isConnected() async => const Right(true);

  @override
  Future<Either<Failure, bool>> connect(String mac) async => const Right(true);

  @override
  Future<Either<Failure, bool>> writeBytes(List<int> bytes) {
    writes++;
    return writeGate?.future ?? Future.value(const Right(true));
  }

  @override
  Future<Either<Failure, bool>> isBluetoothEnabled() async => const Right(true);
  @override
  Future<Either<Failure, bool>> disconnect() async => const Right(true);
  @override
  Future<Either<Failure, bool>> connectBuiltIn() async => const Right(true);
  @override
  Future<Either<Failure, bool>> disconnectBuiltIn() async => const Right(true);
  @override
  Future<Either<Failure, bool>> writeBytesBuiltIn(List<int> b) async =>
      const Right(true);
}

void main() {
  group('PRN-003 / PRN-013 guarded printer calls', () {
    test('a call that never answers times out as a failure', () async {
      final never = Completer<bool>();
      final r = await PrinterDataSourceImpl.guarded(
        () => never.future,
        timeout: const Duration(milliseconds: 50),
        failureKey: 'printing.write_failed',
      );
      expect(r, isA<Left<Failure, bool>>());
      expect((r as Left).value.message, 'printing.timeout');
    });

    test('false or an exception is a failure and the op runs once', () async {
      var calls = 0;
      final r1 = await PrinterDataSourceImpl.guarded(
        () async {
          calls++;
          throw Exception('socket closed');
        },
        timeout: const Duration(seconds: 1),
        failureKey: 'printing.write_failed',
      );
      expect(r1, isA<Left<Failure, bool>>());
      expect(calls, 1, reason: 'no blind retry (would print twice)');

      final r2 = await PrinterDataSourceImpl.guarded(
        () async => false,
        timeout: const Duration(seconds: 1),
        failureKey: 'printing.connect_failed',
      );
      expect((r2 as Left).value.message, 'printing.connect_failed');
    });

    test('true is success', () async {
      final r = await PrinterDataSourceImpl.guarded(
        () async => true,
        timeout: const Duration(seconds: 1),
        failureKey: 'x',
      );
      expect(r, isA<Right<Failure, bool>>());
    });
  });

  test('PRN-012 a second tap while printing does not print twice', () async {
    final ds = _FakePrinter()..writeGate = Completer();
    final bloc = PrinterBloc(dataSource: ds);
    bloc.add(const PrintReceipt(mac: 'AA:BB', bytes: [1, 2, 3]));
    bloc.add(const PrintReceipt(mac: 'AA:BB', bytes: [1, 2, 3]));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    ds.writeGate!.complete(const Right(true));
    await bloc.stream.firstWhere((s) => s.printStatus == Status.success);
    expect(ds.writes, 1);
    await bloc.close();
  });

  test('PRN-005 the built-in check does not hide a device-list failure',
      () async {
    final ds = _FakePrinter();
    final bloc = PrinterBloc(dataSource: ds);
    bloc
      ..add(const LoadPairedDevices())
      ..add(const CheckBuiltInPrinter());
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(bloc.state.devicesStatus, Status.failure);
    expect(bloc.state.errorMessage, 'bluetooth permission denied');
    expect(bloc.state.isBuiltInPrinter, isTrue);
    await bloc.close();
  });

  test('PRN-005 copyWith can clear nullable fields', () {
    const s = PrinterState(connectedMac: 'AA', errorMessage: 'old');
    final c = s.copyWith(clearError: true, clearConnectedMac: true);
    expect(c.errorMessage, isNull);
    expect(c.connectedMac, isNull);
    expect(s.copyWith().errorMessage, 'old');
  });
}
