import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/utils/helper.dart';
import '../../../shared/presentation/widgets/report_date_range_fields.dart';
import 'branch_profit_filter_card.dart';

class DailySalesSection extends StatelessWidget {
  final bool isEnabled;
  final DateTime dailyFrom;
  final DateTime dailyTo;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<DateTime> onDailyFromChanged;
  final ValueChanged<DateTime> onDailyToChanged;

  const DailySalesSection({
    super.key,
    required this.isEnabled,
    required this.dailyFrom,
    required this.dailyTo,
    required this.onEnabledChanged,
    required this.onDailyFromChanged,
    required this.onDailyToChanged,
  });

  @override
  Widget build(BuildContext context) {
    return BranchProfitFilterCard(
      title: 'daily_sales'.tr(),
      leading: const _DailySalesIcon(),
      child: Column(
        children: [
          DailySalesToggle(
            isEnabled: isEnabled,
            onTap: () => onEnabledChanged(!isEnabled),
          ),
          if (isEnabled) ...[
            SizedBox(height: 6.h),
            ReportDateRangeRow(
              fromDate: dailyFrom,
              toDate: dailyTo,
              onFromChanged: onDailyFromChanged,
              onToChanged: onDailyToChanged,
            ),
          ],
        ],
      ),
    );
  }
}

class _DailySalesIcon extends StatelessWidget {
  const _DailySalesIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(5.w),
      decoration: BoxDecoration(
        color: AppColors.blue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Icon(Icons.today, color: AppColors.blue, size: 16.sp),
    );
  }
}

class DailySalesToggle extends StatelessWidget {
  final bool isEnabled;
  final VoidCallback onTap;

  const DailySalesToggle({
    super.key,
    required this.isEnabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const color = AppColors.blue;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Icon(
              isEnabled ? Icons.check_circle : Icons.circle_outlined,
              color: isEnabled ? color : AppColors.textMuted,
              size: 16.sp,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  !isEnabled
                      ? 'daily_sales_enabled'.tr()
                      : 'daily_sales_disabled'.tr(),
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: isEnabled ? FontWeight.w600 : FontWeight.w400,
                    color: isEnabled ? color : AppColors.textDark,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  isEnabled
                      ? 'daily_sales_enabled_hint'.tr()
                      : 'daily_sales_disabled_hint'.tr(),
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          _DailySalesSwitch(isEnabled: isEnabled),
        ],
      ),
    );
  }
}

class _DailySalesSwitch extends StatelessWidget {
  final bool isEnabled;

  const _DailySalesSwitch({required this.isEnabled});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 44.w,
      height: 24.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        color: isEnabled
            ? AppColors.blue
            : AppColors.line.withValues(alpha: 0.5),
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: isEnabled
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Container(
          margin: EdgeInsets.all(2.w),
          width: 20.w,
          height: 20.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 4.r,
                offset: Offset(0, 1.h),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
