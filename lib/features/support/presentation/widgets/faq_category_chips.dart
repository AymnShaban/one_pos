import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../data/models/faq_item.dart';
import 'faq_tile.dart';

class FaqCategoryChips extends StatelessWidget {
  const FaqCategoryChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final FaqCategory? selected;
  final ValueChanged<FaqCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FaqCategoryChip(
            label: 'faq.all'.tr(),
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          ...FaqCategory.values.map(
            (c) => Padding(
              padding: EdgeInsetsDirectional.only(start: 8.w),
              child: FaqCategoryChip(
                label: c.label,
                icon: c.icon,
                selected: selected == c,
                onTap: () => onSelected(selected == c ? null : c),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FaqCategoryChip extends StatelessWidget {
  const FaqCategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.brand : AppColors.card,
          borderRadius: BorderRadius.circular(999.r),
          border: Border.all(
            color: selected ? AppColors.brand : AppColors.line,
          ),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16.sp,
                color: selected ? Colors.white : AppColors.textMuted,
              ),
              SizedBox(width: 6.w),
            ],
            Text(
              label,
              style: AppTextTheme.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
