import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/quantity.dart';

class StockMetricCell extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const StockMetricCell({
    super.key,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10.sp,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),

        SizedBox(height: 2.h),

        Text(
          value,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class StockEditableMetric extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSubmitted;

  const StockEditableMetric({
    super.key,
    required this.label,
    required this.controller,
    required this.focusNode,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10.sp,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),

        SizedBox(height: 2.h),

        SizedBox(
          width: 58.w,
          height: 28.h,
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            textAlign: TextAlign.center,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: const [
              StockQuantityInputFormatter(Quantity.decimals),
            ],
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: AppColors.brandLight,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 4.w,
                vertical: 3.h,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6.r),
                borderSide: const BorderSide(color: AppColors.borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6.r),
                borderSide: const BorderSide(
                  color: AppColors.brand,
                  width: 1.2,
                ),
              ),
            ),
            onFieldSubmitted: onSubmitted,
          ),
        ),
      ],
    );
  }
}

class StockQuantityInputFormatter extends TextInputFormatter {
  final int decimalRange;

  const StockQuantityInputFormatter(this.decimalRange);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    const d = '[0-9٠-٩۰-۹]';
    final regExp = RegExp('^$d*[.,٫]?$d{0,$decimalRange}\$');

    return regExp.hasMatch(newValue.text) ? newValue : oldValue;
  }
}
