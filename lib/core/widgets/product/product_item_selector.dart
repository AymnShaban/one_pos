import '../../../features/basket/basket_imports.dart';
import '../../utils/helper.dart';
import '../../models/item_model.dart';
import 'product_line_quantities.dart';

class ProductItemSelector extends StatelessWidget {
  const ProductItemSelector({super.key, required this.product});

  final ItemModel product;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      BasketBloc,
      BaseState<ItemModel>,
      ProductLineQuantities
    >(
      selector: (state) =>
          ProductLineQuantities.of(product.productId, state.items),
      builder: (context, lines) {
        return EnhancedProductItem(
          product: product,
          initialIsFavorite: false,
          initialIsInCart: lines.byLine.isNotEmpty,
          initialQuantity: 0,
          lineQuantities: lines,
        );
      },
    );
  }
}
