import 'package:hive/hive.dart';

import '../../features/stock_taking/data/models/invoice_product.dart';

part 'barren_invoice_model.g.dart';

@HiveType(typeId: 1)
class BarrenInvoiceModel {
  @HiveField(0)
  final DateTime savedAt;
  @HiveField(1)
  final List<InvoiceProduct> products;

  BarrenInvoiceModel({required this.savedAt, required this.products});
}
