part of 'product_item.dart';

mixin _ProductCartActions on State<EnhancedProductItem> {
  late int _quantity;
  bool _isProcessing = false;

  ItemModel get _basketItem;

  UserModel? _requireUser(String messageKey) {
    final user = getIt<IUserCache>().getUserModel();
    if (user == null && mounted) {
      showCustomSnackBar(
        context,
        messageKey.tr(),
        type: AppSnackBarType.warning,
      );
      Navigator.pushReplacement(context, LoginScreen.route());
    }
    return user;
  }

  void _warnMaxQuantity() {
    if (mounted) {
      showCustomSnackBar(
        context,
        'max_quantity_reached'.tr(),
        type: AppSnackBarType.warning,
      );
    }
  }

  void _guarded(Future<void> Function() action) {
    if (_isProcessing) return;
    _isProcessing = true;
    action().whenComplete(() {
      if (mounted) _isProcessing = false;
    });
  }

  Future<void> _addToCart() async {
    final customerModel = _requireUser('please_log_in_to_add_to_cart');
    if (customerModel == null) return;

    if (Quantity.exceedsStock(_quantity + 1, widget.product.stockQuantity)) {
      _warnMaxQuantity();
      return;
    }

    setState(() {
      _quantity++;
    });

    _dispatchToBasket(customerId: customerModel.id, quantity: _quantity);
  }

  Future<void> _incrementQuantity() async {
    final customerModel = _requireUser('please_log_in_to_add_to_cart');
    if (customerModel == null) return;

    if (Quantity.exceedsStock(_quantity + 1, widget.product.stockQuantity)) {
      _warnMaxQuantity();
      return;
    }

    if (_quantity >= 1) {
      await _showQuantityDialog(isFromDecrement: false);
    } else {
      setState(() {
        _quantity++;
      });

      if (context.mounted) {
        _dispatchToBasket(customerId: customerModel.id, quantity: _quantity);
      }
    }
  }

  Future<void> _decrementQuantity() async {
    if (_requireUser('please_log_in_to_manage_cart') == null) return;

    if (_quantity > 1) {
      await _showQuantityDialog(isFromDecrement: true);
    } else {
      setState(() {
        _quantity--;
        context.read<BasketBloc>().add(
          DeleteBasketItem(
            widget.product.productId,
            _basketItem.barCode,
            unitValue: _basketItem.unitValue,
            matchUnit: true,
          ),
        );
        context.read<BasketBloc>().add(const FetchBasketItems());
      });
    }
  }

  void _dispatchToBasket({required int customerId, required int quantity}) {
    final item = _basketItem;
    context.read<AddToBasketBloc>().add(
      AddToBasket(
        AddToBasketRequest(
          customerID: customerId,
          productID: item.productId,
          productBarcode: item.barCode,
          item: item,
          quantity: quantity,
        ),
      ),
    );
    context.read<BasketBloc>().add(const FetchBasketItems());
  }

  Future<void> _showQuantityDialog({required bool isFromDecrement}) async {
    final title = isFromDecrement
        ? 'basket.quantity_prompt_decrease'.tr()
        : 'basket.quantity_prompt_increase'.tr();

    final entered = await QuantityPromptDialog.show(context, title: title);
    if (entered == null || !mounted) return;

    final customerModel = _requireUser('please_log_in_to_add_to_cart');
    if (customerModel == null) return;

    final stock = widget.product.stockQuantity;
    var target = entered;
    if (Quantity.exceedsStock(target, stock)) {
      target = Quantity.wholeFloor(stock);
      _warnMaxQuantity();
    }

    if (target == _quantity) return;
    if (!mounted) return;

    setState(() {
      _quantity = target;
    });

    _dispatchToBasket(customerId: customerModel.id, quantity: target);
  }
}
