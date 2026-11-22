import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../domain/receipt_branding.dart';

/// The locked "Powered by TheOne" entry shown last in the elements list.
///
/// Purely informational: no drag handle, no visibility toggle, no menu. The
/// branding itself is enforced by the renderer/print layer, never by this tile.
class ProtectedBrandingTile extends StatelessWidget {
  const ProtectedBrandingTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('protected_branding_tile'),
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 10.h, 12.w, 10.h),
      decoration: BoxDecoration(
        color: AppColors.sandColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.sandBorderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: AppColors.sandBorderColor.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(Icons.lock_outline, color: AppColors.gold, size: 20.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ReceiptBranding.poweredBy,
                  textDirection: TextDirection.ltr,
                  style: AppTextTheme.body2Bold.copyWith(
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'receipt_designer.branding_protected'.tr(),
                  style: AppTextTheme.caption.copyWith(color: AppColors.gold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
