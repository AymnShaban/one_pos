import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/helper/helper.dart';
import '../../../main/support/presentation/screens/faq_screen.dart';
import '../../../main/support/presentation/screens/support_screen.dart';

/// "Need help?" block on the activation screen. Opens the SAME Help & Support
/// screens Settings uses ([SupportScreen], [FaqScreen]). Both are
/// self-contained (local cubit + static repository, no session/activation/
/// network dependency), so they work before activation; they are pushed on top
/// of the activation screen and their back button pops straight back to it.
class ActivationHelpSection extends StatelessWidget {
  const ActivationHelpSection({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.mainAppColor.withValues(alpha: 0.25),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: AppColors.mainAppColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.support_agent_rounded,
                    color: AppColors.mainAppColor, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'auth.need_help'.tr(),
                      style: AppTextTheme.body2Bold
                          .copyWith(color: AppColors.black),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'auth.need_help_subtitle'.tr(),
                      style: AppTextTheme.caption
                          .copyWith(color: AppColors.grey, height: 1.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('activation_help_support_button'),
                  onPressed: () => _open(context, const SupportScreen()),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.mainAppColor,
                    side: BorderSide(color: AppColors.mainAppColor),
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r)),
                  ),
                  icon: Icon(Icons.headset_mic_rounded, size: 18.sp),
                  label: Text(
                    'settings.support'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.captionBold
                        .copyWith(color: AppColors.mainAppColor),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('activation_help_faq_button'),
                  onPressed: () => _open(context, const FaqScreen()),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.mainAppColor,
                    side: BorderSide(
                        color: AppColors.mainAppColor.withValues(alpha: 0.4)),
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r)),
                  ),
                  icon: Icon(Icons.quiz_outlined, size: 18.sp),
                  label: Text(
                    'settings.faq'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.captionBold
                        .copyWith(color: AppColors.mainAppColor),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
