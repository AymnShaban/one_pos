import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../data/models/receipt_template.dart';
import 'element_props_controls.dart';
import 'element_ui.dart';

class ElementSheetTitle extends StatelessWidget {
  const ElementSheetTitle({super.key, required this.type});

  final ReceiptElementType type;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(elIcon(type), color: AppColors.mainAppColor, size: 22.sp),
        SizedBox(width: 8.w),
        Text(
          elLabel(type),
          style: AppTextTheme.titleSmallBold.copyWith(
            color: AppColors.textDark,
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.close, color: AppColors.grey, size: 22.sp),
        ),
      ],
    );
  }
}

class PropsLabeledCard extends StatelessWidget {
  const PropsLabeledCard({
    super.key,
    required this.label,
    required this.child,
    this.gap,
  });

  final String label;
  final Widget child;
  final double? gap;

  @override
  Widget build(BuildContext context) {
    return PropsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PropsLabel(label),
          if (gap != null) SizedBox(height: gap),
          child,
        ],
      ),
    );
  }
}

class FontSizeSlider extends StatelessWidget {
  const FontSizeSlider({
    super.key,
    required this.fontSize,
    required this.onChanged,
  });

  final double fontSize;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Slider(
            min: 8,
            max: 28,
            divisions: 20,
            activeColor: AppColors.mainAppColor,
            value: fontSize.clamp(8, 28),
            onChanged: onChanged,
          ),
        ),
        SizedBox(width: 8.w),
        SizedBox(
          width: 28.w,
          child: Text(
            fontSize.round().toString(),
            textAlign: TextAlign.center,
            style: AppTextTheme.body1Bold.copyWith(color: AppColors.textDark),
          ),
        ),
      ],
    );
  }
}

class RemoveElementButton extends StatelessWidget {
  const RemoveElementButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(Icons.delete_outline, color: AppColors.red, size: 20.sp),
      label: Text(
        'receipt_designer.remove'.tr(),
        style: AppTextTheme.body2Bold.copyWith(color: AppColors.red),
      ),
    );
  }
}
