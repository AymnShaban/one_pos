part of '../../new_invoice_imports.dart';

class CartItemsTable extends StatelessWidget {
  final List<CartItemModel> items;
  final void Function(int index, double price)   onPriceEdit;
  final void Function(int index, num discount)   onDiscountEdit;
  final void Function(int index, String note)    onNoteEdit;
  final void Function(int productId)             onRemove;

  const CartItemsTable({
    super.key,
    required this.items,
    required this.onPriceEdit,
    required this.onDiscountEdit,
    required this.onNoteEdit,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final active = items.where((i) => i.rowState != 'D').toList();
    if (active.isEmpty) return const SizedBox();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: AppColors.mainAppColor,
              borderRadius:
              BorderRadius.vertical(top: Radius.circular(12.r)),
            ),
            child: Row(
              children: [
                _HeaderCell('new_invoice.item'.tr(),             flex: 3),
                _HeaderCell('new_invoice.discount_percent'.tr(), flex: 2),
                _HeaderCell('new_invoice.quantity'.tr(),         flex: 1),
                _HeaderCell('new_invoice.price'.tr(),            flex: 2),
                _HeaderCell('new_invoice.total'.tr(),            flex: 2),
                _HeaderCell('new_invoice.balance'.tr(),          flex: 2),
                SizedBox(width: 24.w),
              ],
            ),
          ),

          ...active.asMap().entries.map((entry) {
            final i    = entry.key;
            final item = entry.value;
            return Column(
              children: [
                _CartRow(
                  item:           item,
                  index:          i,
                  onPriceEdit:    onPriceEdit,
                  onDiscountEdit: onDiscountEdit,
                  onNoteEdit:     onNoteEdit,
                  onRemove:       () => onRemove(item.productId),
                ),
                if (i != active.length - 1)
                  Divider(
                    height: 1,
                    color: AppColors.backgroundColor,
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final int flex;

  const _HeaderCell(this.text, {this.flex = 1});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTextTheme.labelSmall.copyWith(
          color: AppColors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _CartRow extends StatelessWidget {
  final CartItemModel item;
  final int index;
  final void Function(int, double) onPriceEdit;
  final void Function(int, num)    onDiscountEdit;
  final void Function(int, String) onNoteEdit;
  final VoidCallback               onRemove;

  const _CartRow({
    required this.item,
    required this.index,
    required this.onPriceEdit,
    required this.onDiscountEdit,
    required this.onNoteEdit,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('cart_${item.productId}_$index'),
      background: Container(
        color: AppColors.redBg,
        alignment: Alignment.centerLeft,
        padding: EdgeInsets.only(left: 16.w),
        child: Icon(Icons.delete_outline, color: AppColors.red),
      ),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: GestureDetector(
                onTap: () =>
                    _showNoteDialog(context, item.notes, index),
                child: Text(
                  item.productArName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.labelMedium11
                      .copyWith(color: AppColors.black),
                ),
              ),
            ),

            Expanded(
              flex: 2,
              child: GestureDetector(
                onTap: () => _showDiscountDialog(
                    context, item.discountPercent, index),
                child: Text(
                  '${item.discountPercent}%',
                  textAlign: TextAlign.center,
                  style: AppTextTheme.labelSmall
                      .copyWith(color: AppColors.red),
                ),
              ),
            ),

            Expanded(
              flex: 1,
              child: Text(
                item.quantity % 1 == 0
                    ? '${item.quantity.toInt()}'
                    : item.quantity.toStringAsFixed(2),
                textAlign: TextAlign.center,
                style: AppTextTheme.labelSmall
                    .copyWith(color: AppColors.black),
              ),
            ),

            Expanded(
              flex: 2,
              child: GestureDetector(
                onTap: () =>
                    _showPriceDialog(context, item.price, index),
                child: Text(
                  item.price.toStringAsFixed(2),
                  textAlign: TextAlign.center,
                  style: AppTextTheme.labelSmall.copyWith(
                    color: AppColors.mainAppColor,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),

            Expanded(
              flex: 2,
              child: Text(
                item.lineTotal.toStringAsFixed(2),
                textAlign: TextAlign.center,
                style: AppTextTheme.labelSmall
                    .copyWith(color: AppColors.black),
              ),
            ),

            Expanded(
              flex: 2,
              child: Text(
                '${item.stockQuantity}',
                textAlign: TextAlign.center,
                style: AppTextTheme.labelSmall
                    .copyWith(color: AppColors.grey),
              ),
            ),

            GestureDetector(
              onTap: onRemove,
              child: Icon(
                Icons.close_rounded,
                color: AppColors.red,
                size: 18.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPriceDialog(
      BuildContext context, double current, int idx) {
    showDialog(
      context: context,
      builder: (_) => _EditDialog(
        title: 'new_invoice.edit_item_price'.tr(),
        initialValue: current.toString(),
        onConfirm: (text) {
          final v = double.tryParse(text);
          if (v != null) onPriceEdit(idx, v);
        },
      ),
    );
  }

  void _showDiscountDialog(
      BuildContext context, num current, int idx) {
    showDialog(
      context: context,
      builder: (_) => _EditDialog(
        title:        'new_invoice.edit_discount_percent'.tr(),
        initialValue: current.toString(),
        suffix:       '%',
        onConfirm: (text) {
          final v = num.tryParse(text);
          if (v != null) onDiscountEdit(idx, v);
        },
      ),
    );
  }

  void _showNoteDialog(
      BuildContext context, String current, int idx) {
    showDialog(
      context: context,
      builder: (_) => _EditDialog(
        title:        'new_invoice.add_note'.tr(),
        initialValue: current,
        isText:       true,
        onConfirm:    (text) => onNoteEdit(idx, text),
      ),
    );
  }
}
