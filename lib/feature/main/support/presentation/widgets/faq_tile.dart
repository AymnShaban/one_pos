import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../domain/entities/faq_item.dart';

extension FaqCategoryUi on FaqCategory {
  String get label => switch (this) {
        FaqCategory.language => 'faq.category.language'.tr(),
        FaqCategory.operation => 'faq.category.operation'.tr(),
        FaqCategory.integration => 'faq.category.integration'.tr(),
        FaqCategory.support => 'faq.category.support'.tr(),
        FaqCategory.security => 'faq.category.security'.tr(),
      };

  IconData get icon => switch (this) {
        FaqCategory.language => Icons.translate_rounded,
        FaqCategory.operation => Icons.cloud_sync_rounded,
        FaqCategory.integration => Icons.hub_rounded,
        FaqCategory.support => Icons.support_agent_rounded,
        FaqCategory.security => Icons.lock_rounded,
      };
}

class FaqTile extends StatelessWidget {
  const FaqTile({
    super.key,
    required this.item,
    required this.expanded,
    required this.onTap,
  });

  final FaqItem item;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: expanded ? AppColors.brand : AppColors.line,
          width: expanded ? 1.4 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(14.w),
              child: Row(
                children: [
                  Container(
                    width: 38.w,
                    height: 38.w,
                    decoration: BoxDecoration(
                      color: expanded ? AppColors.brand : AppColors.brandLight,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      item.category.icon,
                      size: 20.sp,
                      color: expanded ? Colors.white : AppColors.brand,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      item.question,
                      style: AppTextTheme.body2Bold.copyWith(
                        height: 1.4,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 220),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 24.sp,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: double.infinity,
              child: expanded
                  ? Padding(
                      padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 16.h),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: AppColors.brandLight,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          item.answer,
                          style: AppTextTheme.body2.copyWith(
                            height: 1.7,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}
