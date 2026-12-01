import 'package:easy_localization/easy_localization.dart';

import 'package:one_pos/core/utils/helper.dart';

class ActivationInstructionsCard extends StatelessWidget {
  const ActivationInstructionsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.brandLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.mainAppColor.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              color: AppColors.mainAppColor,
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'auth.activation_info_title'.tr(),
                  style: AppTextTheme.body2Bold.copyWith(
                    color: AppColors.textDark,
                    fontSize: 14.sp,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'auth.activation_info_body'.tr(),
                  style: AppTextTheme.body2.copyWith(
                    color: AppColors.textDark,
                    fontSize: 13.sp,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'auth.activation_info_hint'.tr(),
                  style: AppTextTheme.caption.copyWith(
                    color: AppColors.textSubtle,
                    fontSize: 12.sp,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
