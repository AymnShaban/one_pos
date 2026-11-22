part of '../new_invoice_imports.dart';

/// Thin wrapper over `print_bluetooth_thermal` returning [Either] to match the
/// project's data-source style. Bluetooth Classic / SPP only (Android).
abstract interface class PrinterDataSource {
  Future<Either<Failure, List<BluetoothInfo>>> pairedDevices();
  Future<Either<Failure, bool>> isBluetoothEnabled();
  Future<Either<Failure, bool>> isConnected();
  Future<Either<Failure, bool>> connect(String mac);
  Future<Either<Failure, bool>> disconnect();
  Future<Either<Failure, bool>> writeBytes(List<int> bytes);

  // ✅ دوال جديدة للطابعة المدمجة
  Future<Either<Failure, bool>> isBuiltInPrinterAvailable();
  Future<Either<Failure, bool>> connectBuiltIn();
  Future<Either<Failure, bool>> disconnectBuiltIn();
  Future<Either<Failure, bool>> writeBytesBuiltIn(List<int> bytes);
}

class PrinterDataSourceImpl implements PrinterDataSource {
  // ✅ متغيرات الطابعة المدمجة
  static const String BUILT_IN_PRINTER_MAC = "BUILT_IN";
  bool _isBuiltInPrinter = false;
  bool _builtInConnected = false;

  /// PRN-003: an unreachable / powered-off printer must not leave the print
  /// sheet "busy" forever.
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration writeTimeout = Duration(seconds: 30);

  /// Runs a printer plugin call with a timeout and maps the outcome to the
  /// data-source result. `false`, a timeout or an exception are failures —
  /// never retried here (a retry after a partial write would print part of
  /// the receipt twice, PRN-013).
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

  @override
  Future<Either<Failure, List<BluetoothInfo>>> pairedDevices() async {
    try {
      final devices = await PrintBluetoothThermal.pairedBluetooths;
      return Right(devices);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isBluetoothEnabled() async {
    try {
      return Right(await PrintBluetoothThermal.bluetoothEnabled);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isConnected() async {
    try {
      // ✅ تحقق من الطابعة المدمجة أولاً
      if (_isBuiltInPrinter) {
        return Right(_builtInConnected);
      }
      return Right(await PrintBluetoothThermal.connectionStatus);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> connect(String mac) async {
    try {
      // ✅ إذا كان MAC للطابعة المدمجة
      if (mac == BUILT_IN_PRINTER_MAC) {
        _isBuiltInPrinter = true;
        _builtInConnected = true;
        return const Right(true);
      } else {
        // ✅ للبلوتوث الخارجي (الكود القديم)
        _isBuiltInPrinter = false;
        return guarded(
          () => PrintBluetoothThermal.connect(macPrinterAddress: mac),
          timeout: connectTimeout,
          failureKey: 'printing.connect_failed',
        );
      }
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> disconnect() async {
    try {
      // ✅ إذا كانت طابعة مدمجة
      if (_isBuiltInPrinter) {
        _isBuiltInPrinter = false;
        _builtInConnected = false;
        return const Right(true);
      }
      // ✅ للبلوتوث الخارجي
      return Right(await PrintBluetoothThermal.disconnect);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> writeBytes(List<int> bytes) async {
    try {
      // ✅ إذا كانت طابعة مدمجة
      // Same socket write for the built-in and the external printer; one
      // attempt only (PRN-013), bounded by a timeout (PRN-003).
      return guarded(
        () => PrintBluetoothThermal.writeBytes(bytes),
        timeout: writeTimeout,
        failureKey: 'printing.write_failed',
      );
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  // ✅ دوال جديدة للطابعة المدمجة

  @override
  Future<Either<Failure, bool>> isBuiltInPrinterAvailable() async {
    try {
      // في أجهزة PAX، الطابعة المدمجة موجودة دائماً
      // بنحاول نكتب أمر بسيط للتأكد
      try {
        final testBytes = [0x1B, 0x40]; // أمر تهيئة الطابعة
        final ok = await PrintBluetoothThermal.writeBytes(testBytes);
        return Right(ok);
      } catch (e) {
        // PRN-001: a failed probe is NOT proof that a built-in printer exists.
        return const Right(false);
      }
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> connectBuiltIn() async {
    try {
      _isBuiltInPrinter = true;
      _builtInConnected = true;
      return const Right(true);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> disconnectBuiltIn() async {
    try {
      _isBuiltInPrinter = false;
      _builtInConnected = false;
      return const Right(true);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> writeBytesBuiltIn(List<int> bytes) async {
    try {
      final ok = await PrintBluetoothThermal.writeBytes(bytes);
      return ok
          ? const Right(true)
          : Left(ServerFailure(message: 'printing.write_failed'.tr()));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}