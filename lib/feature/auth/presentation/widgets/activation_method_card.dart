import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/helper/helper.dart';

/// A premium, tappable activation-method card (icon + title + subtitle) used on
/// the activation screen for the Barcode and NFC alternatives. Mirrors the
/// app's card styling: white surface, rounded corners, subtle accent border.
class ActivationMethodCard extends StatelessWidget {
  const ActivationMethodCard({
    super.key,
    required this.icon,
    required this.titleKey,
    required this.subtitleKey,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String titleKey;
  final String subtitleKey;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 18.h, horizontal: 12.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: accent.withValues(alpha: 0.25),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52.w,
                  height: 52.w,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: accent, size: 26.sp),
                ),
                SizedBox(height: 12.h),
                Text(
                  titleKey.tr(),
                  textAlign: TextAlign.center,
                  style:
                      AppTextTheme.body2Bold.copyWith(color: AppColors.black),
                ),
                SizedBox(height: 4.h),
                Text(
                  subtitleKey.tr(),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption.copyWith(color: AppColors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
