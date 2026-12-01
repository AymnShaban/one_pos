import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/context_extension.dart';
import '../../../../core/utils/quantity.dart';
import '../../data/models/invoice_product.dart';
import 'stock_metric_cells.dart';

class InvoiceItemRow extends StatefulWidget {
  final InvoiceProduct product;
  final VoidCallback onDelete;
  final ValueChanged<double> onRealQuantityChanged;

  const InvoiceItemRow({
    super.key,
    required this.product,
    required this.onDelete,
    required this.onRealQuantityChanged,
  });

  @override
  State<InvoiceItemRow> createState() => _InvoiceItemRowState();
}

class _InvoiceItemRowState extends State<InvoiceItemRow> {
  late TextEditingController _qtyController;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();

    _qtyController = TextEditingController(
      text: _fmt(widget.product.realQuantity),
    );

    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusLost);
  }

  @override
  void didUpdateWidget(InvoiceItemRow oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.product.realQuantity != widget.product.realQuantity &&
        !_focusNode.hasFocus) {
      _qtyController.text = _fmt(widget.product.realQuantity);
    }
  }

  void _onFocusLost() {
    if (!_focusNode.hasFocus) {
      _commitValue();
    }
  }

  void _commitValue() {
    final parsed = Quantity.parse(_qtyController.text);

    if (parsed != null && parsed > 0) {
      if (parsed != Quantity.round(widget.product.realQuantity)) {
        widget.onRealQuantityChanged(parsed.toDouble());
      }
    } else {
      _qtyController.text = _fmt(widget.product.realQuantity);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusLost);
    _focusNode.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  String _fmt(num value) => Quantity.format(value);

  Color _diffColor(num diff) {
    if (diff > 0) return AppColors.greenDark;
    if (diff < 0) return AppColors.red;
    return AppColors.textMuted;
  }

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;

    final product = widget.product;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: AppColors.brand.withValues(alpha: 0.55),
          width: 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  product.displayName(isAr),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),

              SizedBox(width: 8.w),

              InkWell(
                onTap: widget.onDelete,
                borderRadius: BorderRadius.circular(6.r),
                child: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.textMuted,
                    size: 18.sp,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 3.h),

          Text(
            product.barcode,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
              letterSpacing: .2,
            ),
          ),

          SizedBox(height: 7.h),

          const Divider(height: 1, thickness: .7, color: AppColors.borderColor),

          SizedBox(height: 7.h),

          Row(
            children: [
              Expanded(
                child: StockMetricCell(
                  label: 'stock_quantity'.tr(),
                  value: _fmt(product.stockQuantity),
                  valueColor: AppColors.textPrimary,
                ),
              ),

              Container(width: 1, height: 30.h, color: AppColors.borderColor),

              Expanded(
                child: StockEditableMetric(
                  label: 'real_quantity'.tr(),
                  controller: _qtyController,
                  focusNode: _focusNode,
                  onSubmitted: (_) => _commitValue(),
                ),
              ),

              Container(width: 1, height: 30.h, color: AppColors.borderColor),

              Expanded(
                child: StockMetricCell(
                  label: 'result'.tr(),
                  value: _fmt(product.diff),
                  valueColor: _diffColor(product.diff),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
