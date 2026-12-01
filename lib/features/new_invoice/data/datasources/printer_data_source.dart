part of '../../new_invoice_imports.dart';

abstract interface class PrinterDataSource {
  Future<Either<Failure, List<BluetoothInfo>>> pairedDevices();
  Future<Either<Failure, bool>> isBluetoothEnabled();
  Future<Either<Failure, bool>> isConnected();
  Future<Either<Failure, bool>> connect(String mac);
  Future<Either<Failure, bool>> disconnect();
  Future<Either<Failure, bool>> writeBytes(List<int> bytes);

  String? get connectedMac;

  Future<Either<Failure, bool>> isBuiltInPrinterAvailable();
  Future<Either<Failure, bool>> connectBuiltIn();
  Future<Either<Failure, bool>> disconnectBuiltIn();
  Future<Either<Failure, bool>> writeBytesBuiltIn(List<int> bytes);
}

class PrinterDataSourceImpl extends _PrinterLinkKeeper
    implements PrinterDataSource {
  PrinterDataSourceImpl({
    BluetoothPrinterPort? port,
    super.idleDisconnect = const Duration(minutes: 5),
    super.pausedDisconnect = const Duration(seconds: 10),
    this.chunkPause = const Duration(milliseconds: 20),
  }) : _port = port ?? const PluginBluetoothPrinterPort();

  final BluetoothPrinterPort _port;

  final Duration chunkPause;

  static const int writeChunkBytes = 4096;

  static Duration writeTimeoutFor(int bytes) =>
      const Duration(seconds: 15) +
      Duration(milliseconds: bytes * 1000 ~/ (8 * 1024));

  // ignore: constant_identifier_names
  static const String BUILT_IN_PRINTER_MAC = "BUILT_IN";

  static const Set<String> builtInDeviceNames = {'innerprinter'};

  String? _builtInMac;

  @override
  String? get connectedMac => _connectedMac;

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration queryTimeout = Duration(seconds: 5);

  @visibleForTesting
  static Future<Either<Failure, bool>> guarded(
    Future<bool> Function() op, {
    required Duration timeout,
    required String failureKey,
  }) async {
    try {
      final ok = await op().timeout(timeout);
      return ok
          ? const Right(true)
          : Left(ServerFailure(message: failureKey.tr()));
    } on TimeoutException {
      return Left(ServerFailure(message: 'printing.timeout'.tr()));
    } catch (e) {
      return Left(ServerFailure(message: failureKey.tr()));
    }
  }

  Future<Either<Failure, T>> _query<T>(
    Future<T> Function() op,
    String failureKey,
  ) async {
    try {
      return Right(await op().timeout(queryTimeout));
    } catch (_) {
      return Left(ServerFailure(message: failureKey.tr()));
    }
  }

  Future<Failure?> _requireBluetoothOn() async {
    final on = await isBluetoothEnabled();
    return on.fold(
      (f) => f,
      (enabled) => enabled
          ? null
          : ServerFailure(message: 'printing.bluetooth_off'.tr()),
    );
  }

  @override
  Future<Either<Failure, List<BluetoothInfo>>> pairedDevices() async {
    final off = await _requireBluetoothOn();
    if (off != null) return Left(off);
    return _query(() => _port.pairedBluetooths, 'printing.no_bluetooth');
  }

  @override
  Future<Either<Failure, bool>> isBluetoothEnabled() =>
      _query(() => _port.bluetoothEnabled, 'printing.no_bluetooth');

  @override
  Future<Either<Failure, bool>> isConnected() =>
      _query(() => _port.connectionStatus, 'printing.connect_failed');

  @override
  Future<Either<Failure, bool>> connect(String mac) async {
    if (mac == BUILT_IN_PRINTER_MAC) return connectBuiltIn();
    final off = await _requireBluetoothOn();
    if (off != null) return _track(mac, Left(off));
    return _track(
      mac,
      await guarded(
        () => _port.connect(mac),
        timeout: connectTimeout,
        failureKey: 'printing.connect_failed',
      ),
    );
  }

  @override
  Future<Either<Failure, bool>> disconnect() {
    _connectedMac = null;
    _releaseTimer?.cancel();
    _releaseWhenIdle = false;
    return guarded(
      () => _port.disconnect(),
      timeout: connectTimeout,
      failureKey: 'printing.connect_failed',
    );
  }

  @override
  Future<Either<Failure, bool>> writeBytes(List<int> bytes) async {
    _beginWrite();
    try {
      final budget = writeTimeoutFor(bytes.length);
      final clock = Stopwatch()..start();
      var sent = 0;
      while (sent < bytes.length || (bytes.isEmpty && sent == 0)) {
        final end = math.min(sent + writeChunkBytes, bytes.length);
        final remaining = budget - clock.elapsed;
        if (remaining <= Duration.zero) return _abortPartial();
        bool ok;
        try {
          ok = await _port
              .writeBytes(bytes.sublist(sent, end))
              .timeout(remaining);
        } on TimeoutException {
          return _abortPartial();
        } catch (_) {
          ok = false;
        }
        if (!ok) {
          return sent == 0
              ? Left(ServerFailure(message: 'printing.write_failed'.tr()))
              : _abortPartial();
        }
        if (bytes.isEmpty) break;
        sent = end;
        if (sent < bytes.length && chunkPause > Duration.zero) {
          await Future<void>.delayed(chunkPause);
        }
      }
      return const Right(true);
    } finally {
      _endWrite();
    }
  }

  Future<Either<Failure, bool>> _abortPartial() async {
    await disconnect();
    return Left(ServerFailure(message: 'printing.partial_print'.tr()));
  }

  @override
  Future<Either<Failure, bool>> isBuiltInPrinterAvailable() async {
    final enabled = await isBluetoothEnabled();
    if (!enabled.fold((_) => false, (v) => v)) {
      _builtInMac = null;
      return const Right(false);
    }
    final devices = await _query(
      () => _port.pairedBluetooths,
      'printing.no_bluetooth',
    );
    return devices.fold((f) => Left(f), (list) {
      final match = list
          .where(
            (d) => builtInDeviceNames.contains(d.name.trim().toLowerCase()),
          )
          .firstOrNull;
      _builtInMac = match?.macAdress;
      return Right(_builtInMac != null);
    });
  }

  @override
  Future<Either<Failure, bool>> connectBuiltIn() async {
    if (_builtInMac == null) await isBuiltInPrinterAvailable();
    final mac = _builtInMac;
    if (mac == null) {
      return _track(
        BUILT_IN_PRINTER_MAC,
        Left(ServerFailure(message: 'printing.built_in_unavailable'.tr())),
      );
    }
    return _track(
      BUILT_IN_PRINTER_MAC,
      await guarded(
        () => _port.connect(mac),
        timeout: connectTimeout,
        failureKey: 'printing.connect_failed',
      ),
    );
  }

  @override
  Future<Either<Failure, bool>> disconnectBuiltIn() => disconnect();

  @override
  Future<Either<Failure, bool>> writeBytesBuiltIn(List<int> bytes) =>
      writeBytes(bytes);
}
