part of '../../basket_imports.dart';

class ProductBasketItem extends StatefulWidget {
  final ItemModel item;
  final BasketBloc bloc;

  const ProductBasketItem({super.key, required this.item, required this.bloc});

  static Key lineKey(ItemModel item) => ValueKey<String>(
    'basket_line_${item.productId}_${item.barCode}_${item.unitValue ?? 1}',
  );

  @override
  State<ProductBasketItem> createState() => _ProductBasketItemState();
}

class _ProductBasketItemState extends State<ProductBasketItem> {
  bool _isProcessing = false;
  bool _dismissed = false;

  Future<void> _showQuantityDialog({required bool isFromDecrement}) async {
    final title = isFromDecrement
        ? 'basket.quantity_prompt_decrease'.tr()
        : 'basket.quantity_prompt_increase'.tr();

    final newTotal = await QuantityPromptDialog.show(
      context,
      title: title,
      initialText: Quantity.format(widget.item.salesQuantity),
      backgroundColor: context.isDarkMode
          ? AppColors.codGray
          : AppColors.backgroundColor,
    );
    if (newTotal == null || !mounted) return;
    final customerModel = getIt<IUserCache>().getUserModel();
    if (customerModel == null) return;

    final diff = newTotal - widget.item.salesQuantity;

    if (diff != 0) {
      setState(() => _isProcessing = true);

      if (mounted) {
        _submitQuantity(customerModel.id, newTotal);
      }
    }
  }

  void _submitQuantity(int customerId, int quantity) {
    context.read<AddToBasketBloc>().add(
      AddToBasket(
        AddToBasketRequest(
          customerID: customerId,
          productID: widget.item.productId,
          productBarcode: widget.item.barCode,
          item: widget.item,
          quantity: quantity,
        ),
      ),
    );

    context.read<BasketBloc>().add(const FetchBasketItems());
  }

  Future<bool> _confirmDismiss(DismissDirection direction) async {
    if (_isProcessing || _dismissed) return false;
    final confirmed = await BasketDeleteDialog.show(context);
    return confirmed == true && mounted && !_dismissed;
  }

  void _onDismissed(DismissDirection direction) {
    if (_dismissed) return;
    _dismissed = true;
    widget.bloc.add(RemoveBasketLine(widget.item));
  }

  void _stopProcessing(BuildContext context, Status status) {
    if (status == Status.success || status == Status.failure) {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _dispatchEdit(ItemModel? updated) {
    if (updated == null) return;
    context.read<BasketBloc>().add(EditBasketItem(updated));
  }

  @override
  Widget build(BuildContext context) {
    if (_dismissed) return const SizedBox.shrink();
    final isAr = context.isArabic;
    final item = widget.item;
    final editor = BasketLineEditor(item);
    final pricing = BasketLineEditor.pricing;

    return MultiBlocListener(
      listeners: [
        BlocListener<BasketBloc, BaseState<ItemModel>>(
          listener: (context, state) => _stopProcessing(context, state.status),
        ),
        BlocListener<AddToBasketBloc, BaseState<void>>(
          listener: (context, state) => _stopProcessing(context, state.status),
        ),
      ],
      child: Dismissible(
        key: ProductBasketItem.lineKey(item),
        direction: DismissDirection.horizontal,
        confirmDismiss: _confirmDismiss,
        onDismissed: _onDismissed,
        child: InkWell(
          onTap: _isProcessing
              ? null
              : () => _showQuantityDialog(isFromDecrement: false),
          child: Opacity(
            opacity: _isProcessing ? 0.5 : 1,
            child: Container(
              decoration: BoxDecoration(
                color: context.isDarkMode ? AppColors.codGray : Colors.white,
                border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
              ),
              padding: EdgeInsets.symmetric(horizontal: 8.cw, vertical: 10.ch),
              child: Row(
                children: [
                  BasketTextCell(
                    text: isAr ? item.productArName : item.productEnName,
                    flex: 3,
                    align: TextAlign.start,
                    bold: true,
                  ),
                  BasketPriceGuardedCell(
                    flex: 2,
                    child: BasketEditableCell(
                      flex: 2,
                      value: BasketLineEditor.format(
                        editor.currentDiscountPercent,
                      ),
                      onChanged: (v) => _dispatchEdit(editor.withDiscount(v)),
                      editable: pricing.canApplyDiscounts,
                    ),
                  ),
                  BasketEditableCell(
                    flex: 1,
                    value: BasketLineEditor.format(item.salesQuantity),
                    onChanged: (v) => _dispatchEdit(editor.withQuantity(v)),
                  ),
                  BasketPriceGuardedCell(
                    flex: 2,
                    child: BasketEditableCell(
                      flex: 2,
                      value: editor.effectivePrice.toStringAsFixed(3),
                      decimals: 3,
                      onChanged: (v) => _dispatchEdit(editor.withPrice(v)),
                      editable: pricing.canEditPrices,
                    ),
                  ),
                  BasketPriceGuardedCell(
                    flex: 2,
                    child: BasketTextCell(
                      text: item.totalSplitPrice.toStringAsFixed(3),
                      flex: 2,
                    ),
                  ),
                  BasketTextCell(
                    text: Quantity.format(item.stockQuantity),
                    flex: 2,
                  ),
                  const BasketTextCell(text: '-', flex: 2),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
