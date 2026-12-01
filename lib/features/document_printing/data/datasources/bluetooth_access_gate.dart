part of '../../document_printing_imports.dart';

enum BluetoothAccess { granted, denied, permanentlyDenied }

abstract interface class BluetoothAccessGate {
  Future<BluetoothAccess> ensure();
}

class PluginBluetoothAccessGate implements BluetoothAccessGate {
  const PluginBluetoothAccessGate();

  @override
  Future<BluetoothAccess> ensure() async {
    try {
      final statuses = await bluetoothPrinterPermissions().request();
      if (statuses.values.every((s) => s.isGranted || s.isLimited)) {
        return BluetoothAccess.granted;
      }
      return statuses.values.any((s) => s.isPermanentlyDenied || s.isRestricted)
          ? BluetoothAccess.permanentlyDenied
          : BluetoothAccess.denied;
    } catch (_) {
      return BluetoothAccess.granted;
    }
  }
}
