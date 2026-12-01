import 'package:equatable/equatable.dart';

import '../../models/item_model.dart';
import '../../utils/quantity.dart';

class ProductLineQuantities extends Equatable {
  const ProductLineQuantities(this.byLine);

  factory ProductLineQuantities.of(int productId, Iterable<ItemModel> lines) {
    final byLine = <String, int>{};
    for (final line in lines) {
      if (line.productId != productId) continue;
      byLine[keyOf(line)] = line.salesQuantity.toInt();
    }
    return ProductLineQuantities(byLine);
  }

  final Map<String, int> byLine;

  static String keyOf(ItemModel line) =>
      '${line.barCode}|${Quantity.format(line.unitValue ?? 1)}';

  int quantityOf(ItemModel line) => byLine[keyOf(line)] ?? 0;

  @override
  List<Object?> get props => [byLine];
}
