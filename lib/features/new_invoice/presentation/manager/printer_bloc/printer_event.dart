part of '../../../new_invoice_imports.dart';

abstract class PrinterEvent extends Equatable {
  const PrinterEvent();

  @override
  List<Object?> get props => [];
}

class LoadPairedDevices extends PrinterEvent {
  const LoadPairedDevices();
}

class ConnectPrinter extends PrinterEvent {
  final String mac;

  const ConnectPrinter(this.mac);

  @override
  List<Object?> get props => [mac];
}

class PrintReceipt extends PrinterEvent {
  final String mac;
  final List<int> bytes;

  const PrintReceipt({required this.mac, required this.bytes});

  @override
  List<Object?> get props => [mac, bytes];
}

class ConnectBuiltInPrinter extends PrinterEvent {
  const ConnectBuiltInPrinter();
}

class CheckBuiltInPrinter extends PrinterEvent {
  const CheckBuiltInPrinter();
}

class PrinterPermissionDenied extends PrinterEvent {
  const PrinterPermissionDenied();
}
