import 'package:equatable/equatable.dart';
import '../../../../../core/utils/quantity.dart';
import '../../../data/models/invoice_product.dart';

abstract class InvoiceState extends Equatable {
  const InvoiceState();

  @override
  List<Object?> get props => [];
}

class InvoiceInitial extends InvoiceState {
  const InvoiceInitial();
}

class InvoiceSearching extends InvoiceState {
  const InvoiceSearching();
}

class InvoiceLoaded extends InvoiceState {
  final List<InvoiceProduct> products;

  const InvoiceLoaded({required this.products});

  int get totalItems => products.length;

  num get totalQuantity => Quantity.sum(products.map((p) => p.realQuantity));

  @override
  List<Object?> get props => [products];
}

class InvoiceExporting extends InvoiceState {
  const InvoiceExporting();
}

class InvoiceExported extends InvoiceState {
  final String? filePath;

  const InvoiceExported({this.filePath});

  @override
  List<Object?> get props => [filePath];
}

class InvoiceError extends InvoiceState {
  final String message;

  const InvoiceError({required this.message});

  @override
  List<Object?> get props => [message];
}
