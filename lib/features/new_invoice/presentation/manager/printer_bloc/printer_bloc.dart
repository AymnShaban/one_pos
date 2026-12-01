part of '../../../new_invoice_imports.dart';

class PrinterState extends Equatable {
  final Status devicesStatus;
  final List<BluetoothInfo> devices;
  final String? connectedMac;
  final Status printStatus;
  final String? errorMessage;
  final bool isBuiltInPrinter;
  final bool isBuiltInConnected;

  const PrinterState({
    this.devicesStatus = Status.initial,
    this.devices = const [],
    this.connectedMac,
    this.printStatus = Status.initial,
    this.errorMessage,
    this.isBuiltInPrinter = false,
    this.isBuiltInConnected = false,
  });

  PrinterState copyWith({
    Status? devicesStatus,
    List<BluetoothInfo>? devices,
    String? connectedMac,
    Status? printStatus,
    String? errorMessage,
    bool? isBuiltInPrinter,
    bool? isBuiltInConnected,
    bool clearConnectedMac = false,
    bool clearError = false,
  }) {
    return PrinterState(
      devicesStatus: devicesStatus ?? this.devicesStatus,
      devices: devices ?? this.devices,
      connectedMac: clearConnectedMac
          ? null
          : (connectedMac ?? this.connectedMac),
      printStatus: printStatus ?? this.printStatus,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isBuiltInPrinter: isBuiltInPrinter ?? this.isBuiltInPrinter,
      isBuiltInConnected: isBuiltInConnected ?? this.isBuiltInConnected,
    );
  }

  @override
  List<Object?> get props => [
    devicesStatus,
    devices,
    connectedMac,
    printStatus,
    errorMessage,
    isBuiltInPrinter,
    isBuiltInConnected,
  ];
}

class PrinterBloc extends Bloc<PrinterEvent, PrinterState> {
  final PrinterDataSource _dataSource;

  PrinterBloc({required PrinterDataSource dataSource})
    : _dataSource = dataSource,
      super(const PrinterState()) {
    on<LoadPairedDevices>(_onLoadDevices);
    on<ConnectPrinter>(_onConnect);
    on<PrintReceipt>(_onPrint);
    on<ConnectBuiltInPrinter>(_onConnectBuiltIn);
    on<CheckBuiltInPrinter>(_onCheckBuiltIn);
    on<PrinterPermissionDenied>(_onPermissionDenied);
  }

  Future<void> _onLoadDevices(
    LoadPairedDevices event,
    Emitter<PrinterState> emit,
  ) async {
    emit(state.copyWith(devicesStatus: Status.loading, clearError: true));
    final result = await _dataSource.pairedDevices();
    result.fold(
      (f) => emit(
        state.copyWith(devicesStatus: Status.failure, errorMessage: f.message),
      ),
      (devices) =>
          emit(state.copyWith(devicesStatus: Status.success, devices: devices)),
    );
  }

  Future<void> _onConnect(
    ConnectPrinter event,
    Emitter<PrinterState> emit,
  ) async {
    emit(state.copyWith(printStatus: Status.loading, clearError: true));
    final result = await _dataSource.connect(event.mac);
    result.fold(
      (f) => emit(
        state.copyWith(printStatus: Status.failure, errorMessage: f.message),
      ),
      (_) => emit(
        state.copyWith(
          connectedMac: event.mac,
          isBuiltInPrinter: false,
          isBuiltInConnected: false,
          clearError: true,
          printStatus: Status.success,
        ),
      ),
    );
  }

  Future<void> _onConnectBuiltIn(
    ConnectBuiltInPrinter event,
    Emitter<PrinterState> emit,
  ) async {
    emit(state.copyWith(printStatus: Status.loading, clearError: true));
    final result = await _dataSource.connectBuiltIn();
    result.fold(
      (f) => emit(
        state.copyWith(printStatus: Status.failure, errorMessage: f.message),
      ),
      (_) => emit(
        state.copyWith(
          connectedMac: PrinterDataSourceImpl.BUILT_IN_PRINTER_MAC,
          isBuiltInPrinter: true,
          isBuiltInConnected: true,
          clearError: true,
          printStatus: Status.success,
        ),
      ),
    );
  }

  Future<void> _onCheckBuiltIn(
    CheckBuiltInPrinter event,
    Emitter<PrinterState> emit,
  ) async {
    final result = await _dataSource.isBuiltInPrinterAvailable();
    final available = result.fold((_) => false, (ok) => ok);
    emit(
      state.copyWith(
        isBuiltInPrinter: available,
        isBuiltInConnected: false,
        clearConnectedMac:
            state.connectedMac == PrinterDataSourceImpl.BUILT_IN_PRINTER_MAC,
      ),
    );
  }

  Future<void> _onPermissionDenied(
    PrinterPermissionDenied event,
    Emitter<PrinterState> emit,
  ) async {
    emit(
      state.copyWith(
        devicesStatus: Status.failure,
        devices: const [],
        errorMessage: 'printing.permission_denied'.tr(),
      ),
    );
  }

  Future<void> _onPrint(PrintReceipt event, Emitter<PrinterState> emit) async {
    if (state.printStatus == Status.loading) return;
    emit(state.copyWith(printStatus: Status.loading, clearError: true));

    final isBuiltIn = event.mac == PrinterDataSourceImpl.BUILT_IN_PRINTER_MAC;

    final connected = await _dataSource.isConnected();
    final alreadyOn = connected.fold((_) => false, (v) => v);

    if (!alreadyOn || _dataSource.connectedMac != event.mac) {
      final conn = await _dataSource.connect(event.mac);
      final failed = conn.fold((f) => f, (_) => null);
      if (failed != null) {
        emit(
          state.copyWith(
            printStatus: Status.failure,
            errorMessage: failed.message,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          connectedMac: event.mac,
          isBuiltInPrinter: isBuiltIn,
          isBuiltInConnected: isBuiltIn,
        ),
      );
    }

    final result = await _dataSource.writeBytes(event.bytes);
    final failure = result.fold((f) => f, (_) => null);
    if (failure == null) {
      emit(state.copyWith(printStatus: Status.success));
      return;
    }
    final still = await _dataSource.isConnected();
    final linkUp = still.fold((_) => false, (v) => v);
    emit(
      state.copyWith(
        printStatus: Status.failure,
        errorMessage: failure.message,
        clearConnectedMac: !linkUp,
        isBuiltInConnected: linkUp && state.isBuiltInConnected,
      ),
    );
  }
}
