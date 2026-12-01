part of '../../new_invoice_imports.dart';

abstract interface class BluetoothPrinterPort {
  Future<bool> get bluetoothEnabled;
  Future<List<BluetoothInfo>> get pairedBluetooths;
  Future<bool> get connectionStatus;
  Future<bool> connect(String mac);
  Future<bool> disconnect();
  Future<bool> writeBytes(List<int> bytes);
}

class PluginBluetoothPrinterPort implements BluetoothPrinterPort {
  const PluginBluetoothPrinterPort();

  @override
  Future<bool> get bluetoothEnabled => PrintBluetoothThermal.bluetoothEnabled;
  @override
  Future<List<BluetoothInfo>> get pairedBluetooths =>
      PrintBluetoothThermal.pairedBluetooths;
  @override
  Future<bool> get connectionStatus => PrintBluetoothThermal.connectionStatus;
  @override
  Future<bool> connect(String mac) =>
      PrintBluetoothThermal.connect(macPrinterAddress: mac);
  @override
  Future<bool> disconnect() => PrintBluetoothThermal.disconnect;
  @override
  Future<bool> writeBytes(List<int> bytes) =>
      PrintBluetoothThermal.writeBytes(bytes);
}
