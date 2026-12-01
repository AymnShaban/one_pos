import 'package:easy_localization/easy_localization.dart';
import '../../utils/helper.dart';
import '../../../features/auth/presentation/screens/login_screen.dart';
import '../../../features/basket/basket_imports.dart';
import '../../../features/invoice_setup/invoice_setup_imports.dart';
import '../../models/item_model.dart';
import '../../utils/quantity.dart';
import '../../di/services_imports.dart';
import '../custom_snack_bar.dart';
import '../../../features/auth/data/models/user_model.dart';
import 'product_tile_metrics.dart';
import 'product_price_section.dart';
import 'product_counter_box.dart';
import 'product_tile_image.dart';
import 'product_tile_layout.dart';
import 'product_unit_pricing.dart';
import 'product_unit_selector.dart';
import 'product_line_quantities.dart';
import '../quantity_prompt_dialog.dart';

part 'product_item_cart_actions.dart';

class EnhancedProductItem extends StatefulWidget {
  const EnhancedProductItem({
    super.key,
    required this.product,
    this.initialIsFavorite = false,
    this.initialIsInCart = false,
    this.initialQuantity = 1,
    this.lineQuantities,
  });

  final ItemModel product;
  final bool initialIsFavorite;
  final bool initialIsInCart;
  final int initialQuantity;
  final ProductLineQuantities? lineQuantities;

  @override
  State<EnhancedProductItem> createState() => _EnhancedProductItemState();
}

class _EnhancedProductItemState extends State<EnhancedProductItem>
    with _ProductCartActions {
  ProductUnit? _selectedUnit;

  ProductTileMetrics _m = ProductTileMetrics.forWidth(
    ProductTileMetrics.designWidth,
  );

  @override
  void initState() {
    super.initState();
    _isProcessing = false;
    _selectedUnit = widget.product.units.isNotEmpty
        ? widget.product.units.first
        : null;
    _quantity = _selectedLineQuantity();
  }

  @override
  void didUpdateWidget(covariant EnhancedProductItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    final productChanged =
        oldWidget.product.productId != widget.product.productId;
    if (productChanged) {
      _selectedUnit = widget.product.units.isNotEmpty
          ? widget.product.units.first
          : null;
    }
    if (productChanged ||
        oldWidget.lineQuantities != widget.lineQuantities ||
        oldWidget.initialQuantity != widget.initialQuantity ||
        oldWidget.initialIsInCart != widget.initialIsInCart) {
      setState(() {
        _quantity = _selectedLineQuantity();
      });
    }
  }

  int _selectedLineQuantity() {
    final lines = widget.lineQuantities;
    if (lines == null) return widget.initialQuantity;
    return lines.quantityOf(_basketItem);
  }

  ProductUnitPricing get _pricing =>
      ProductUnitPricing(widget.product, _selectedUnit);

  bool get _canAddToCart {
    if (widget.product.isOutOfStock) return false;
    return !Quantity.exceedsStock(_quantity + 1, widget.product.stockQuantity);
  }

  @override
  ItemModel get _basketItem => _pricing.basketItem;

  void _onUnitChanged(ProductUnit? u) {
    if (u == null || u == _selectedUnit) return;
    setState(() {
      _selectedUnit = u;
      _quantity = _selectedLineQuantity();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.isArabic;
    final productName = isArabic
        ? widget.product.productArName
        : widget.product.productEnName;

    final selectedCurrency = context.select(
      (InvoiceSetupBloc b) => b.state.selectedCurrency,
    );
    final currencyLabel = (selectedCurrency?.currencySymbol.isNotEmpty == true)
        ? selectedCurrency!.currencySymbol
        : (isArabic
              ? (selectedCurrency?.currencyArName ?? '')
              : (selectedCurrency?.currencyEnName ?? ''));

    return LayoutBuilder(
      builder: (context, constraints) {
        _m = ProductTileMetrics.forWidth(
          constraints.hasBoundedWidth
              ? constraints.maxWidth
              : ProductTileMetrics.designWidth.w,
        );
        return _buildCard(productName, currencyLabel, isArabic);
      },
    );
  }

  Widget _buildCard(String productName, String currencyLabel, bool isArabic) {
    final pricing = _pricing;
    final showCounter = !widget.product.isOutOfStock || _quantity > 0;
    return ProductTileLayout(
      metrics: _m,
      name: productName,
      image: ProductTileImage(
        metrics: _m,
        imageSource: widget.product.productImage ?? '',
        isOutOfStock: widget.product.isOutOfStock,
        counter: showCounter
            ? ProductCounterBox(
                metrics: _m,
                quantity: _quantity,
                canAdd: _canAddToCart,
                onAdd: () => _guarded(_addToCart),
                onIncrement: () => _guarded(_incrementQuantity),
                onDecrement: () => _guarded(_decrementQuantity),
              )
            : null,
      ),
      unit: ProductUnitSelector(
        product: widget.product,
        selected: _selectedUnit,
        isArabic: isArabic,
        metrics: _m,
        onChanged: _onUnitChanged,
      ),
      price: ProductPriceSection(
        price: pricing.price,
        priceAfterDiscount: pricing.priceAfterDiscount,
        hasDiscount: pricing.hasDiscount,
        customerQuantity: widget.product.customerQuantity,
        currencyLabel: currencyLabel,
      ),
    );
  }
}
