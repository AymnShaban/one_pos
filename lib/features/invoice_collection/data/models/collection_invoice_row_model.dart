part of '../../invoice_collection_imports.dart';

class CollectionInvoiceRowModel extends Equatable {
  final num invoiceId;
  final num invoiceNo;
  final num customerId;
  final String customerArName;
  final String customerEnName;
  final double totalValue;
  final double remainder;

  const CollectionInvoiceRowModel({
    required this.invoiceId,
    required this.invoiceNo,
    required this.customerId,
    required this.customerArName,
    required this.customerEnName,
    required this.totalValue,
    required this.remainder,
  });

  factory CollectionInvoiceRowModel.fromJson(Map<String, dynamic> json) {
    return CollectionInvoiceRowModel(
      invoiceId: json['InvoiceID'] ?? 0,
      invoiceNo: json['InvoiceNo'] ?? 0,
      customerId: json['CustomerID'] ?? 0,
      customerArName: json['CustomerName'] ?? '',
      customerEnName: json['CustomerEnName'] ?? '',
      totalValue: (json['TotalValue'] ?? 0).toDouble(),
      remainder: (json['Remainder'] ?? 0).toDouble(),
    );
  }

  String displayName(bool isAr) {
    final primary = isAr ? customerArName : customerEnName;
    if (primary.trim().isNotEmpty) return primary;
    final fallback = isAr ? customerEnName : customerArName;
    return fallback.trim().isNotEmpty ? fallback : '#$invoiceNo';
  }

  @override
  List<Object?> get props => [invoiceId, invoiceNo];
}
