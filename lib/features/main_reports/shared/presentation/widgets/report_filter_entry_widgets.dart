import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/utils/helper.dart';

class AdvancedFilterEntryTile extends StatelessWidget {
  final VoidCallback onTap;

  const AdvancedFilterEntryTile({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "advanced_filter".tr(),
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brandDark,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    "advanced_filter_sub".tr(),
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_left, color: AppColors.textMuted, size: 18.sp),
          ],
        ),
      ),
    );
  }
}

class PairedFilterRow extends StatelessWidget {
  final Widget start;
  final Widget end;

  const PairedFilterRow({super.key, required this.start, required this.end});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: 5.w),
            child: start,
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(start: 5.w),
            child: end,
          ),
        ),
      ],
    );
  }
}

class FilterOptionsCard extends StatelessWidget {
  final Widget child;

  const FilterOptionsCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.line),
      ),
      child: child,
    );
  }
}
