import 'package:equatable/equatable.dart';

sealed class InvoiceEvent extends Equatable {
  const InvoiceEvent();

  @override
  List<Object?> get props => [];
}

final class InvoiceProductAdded extends InvoiceEvent {
  final String barcode;
  final num realQuantity;

  const InvoiceProductAdded(this.barcode, {this.realQuantity = 1});

  @override
  List<Object?> get props => [barcode, realQuantity];
}

final class InvoiceProductRemoved extends InvoiceEvent {
  final String id;

  const InvoiceProductRemoved(this.id);

  @override
  List<Object?> get props => [id];
}

final class InvoiceRealQuantityUpdated extends InvoiceEvent {
  final String id;
  final num realQuantity;

  const InvoiceRealQuantityUpdated(this.id, this.realQuantity);

  @override
  List<Object?> get props => [id, realQuantity];
}

final class InvoiceCleared extends InvoiceEvent {
  const InvoiceCleared();
}

final class InvoiceExportRequested extends InvoiceEvent {
  const InvoiceExportRequested();
}
