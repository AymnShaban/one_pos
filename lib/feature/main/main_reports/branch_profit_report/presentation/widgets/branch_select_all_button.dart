import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/helper/helper.dart';

class BranchSelectAllButton extends StatelessWidget {
  final bool allSelected;
  final VoidCallback onTap;

  const BranchSelectAllButton({
    super.key,
    required this.allSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = allSelected ? AppColors.blue : AppColors.textMuted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: allSelected
              ? AppColors.blue.withValues(alpha: 0.1)
              : AppColors.line.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: allSelected
                ? AppColors.blue.withValues(alpha: 0.3)
                : AppColors.line.withValues(alpha: 0.2),
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              allSelected ? Icons.check_box : Icons.check_box_outline_blank,
              color: color,
              size: 16.sp,
            ),
            SizedBox(width: 4.w),
            Text(
              'select_all'.tr(),
              style: TextStyle(
                fontSize: 10.sp,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
