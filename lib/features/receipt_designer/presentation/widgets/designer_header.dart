import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

enum DesignerSaveStatus { unsaved, saving, saved, failed }

class DesignerTitleBlock extends StatelessWidget {
  const DesignerTitleBlock({super.key, required this.status});

  final DesignerSaveStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color dot, Color text, String key) = switch (status) {
      DesignerSaveStatus.unsaved => (
        AppColors.amber,
        AppColors.gold,
        'receipt_designer.unsaved',
      ),
      DesignerSaveStatus.saving => (
        AppColors.mainAppColor,
        AppColors.textMuted,
        'receipt_designer.saving',
      ),
      DesignerSaveStatus.saved => (
        AppColors.green,
        AppColors.green,
        'receipt_designer.saved',
      ),
      DesignerSaveStatus.failed => (
        AppColors.red,
        AppColors.red,
        'receipt_designer.save_failed',
      ),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'receipt_designer.title'.tr(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.titleSmallBold.copyWith(
            color: AppColors.textDark,
          ),
        ),
        SizedBox(height: 2.h),
        Row(
          key: ValueKey('save_status_${status.name}'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7.w,
              height: 7.w,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            SizedBox(width: 6.w),
            Flexible(
              child: Text(
                key.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.caption.copyWith(color: text),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class DesignerSaveButton extends StatelessWidget {
  const DesignerSaveButton({
    super.key,
    required this.onPressed,
    required this.saving,
  });

  final VoidCallback? onPressed;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.h,
      child: FilledButton.icon(
        key: const ValueKey('designer_save_button'),
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.mainAppColor,
          foregroundColor: AppColors.whiteColor,
          disabledBackgroundColor: AppColors.line,
          disabledForegroundColor: AppColors.textMuted,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          textStyle: AppTextTheme.captionBold,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        icon: saving
            ? SizedBox(
                width: 16.w,
                height: 16.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.whiteColor,
                ),
              )
            : Icon(Icons.save_outlined, size: 18.sp),
        label: Text('common.save'.tr()),
      ),
    );
  }
}

class DesignerTabBar extends StatelessWidget implements PreferredSizeWidget {
  const DesignerTabBar({super.key, required this.controller});

  final TabController controller;

  @override
  Size get preferredSize => Size.fromHeight(46.h + 1);

  @override
  Widget build(BuildContext context) {
    Widget tab(IconData icon, String key) => Tab(
      height: 46.h,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20.sp),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(key.tr(), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: TabBar(
        controller: controller,
        indicatorColor: AppColors.mainAppColor,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: AppColors.mainAppColor,
        unselectedLabelColor: AppColors.textMuted,
        labelStyle: AppTextTheme.body2Bold,
        unselectedLabelStyle: AppTextTheme.body2,
        tabs: [
          tab(Icons.filter_none_rounded, 'receipt_designer.elements'),
          tab(Icons.receipt_long_outlined, 'receipt_designer.tab_preview'),
        ],
      ),
    );
  }
}
