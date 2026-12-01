import 'package:easy_localization/easy_localization.dart';

import '../../../../core/utils/helper.dart';

class StatementSummaryInfo extends StatelessWidget {
  const StatementSummaryInfo({
    super.key,
    required this.fromName,
    required this.toName,
    required this.fromDate,
    required this.toDate,
  });

  static final DateFormat _shortFormat = DateFormat('dd/MM');

  final String fromName;
  final String toName;
  final DateTime fromDate;
  final DateTime toDate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.blue, AppColors.blue.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.blue.withValues(alpha: 0.2),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _SummaryChip(
            label: 'from'.tr(),
            value: fromName,
            icon: Icons.arrow_forward,
          ),
          _SummaryChip(label: 'to'.tr(), value: toName, icon: Icons.arrow_back),
          _SummaryChip(
            label: 'period'.tr(),
            value:
                '${_shortFormat.format(fromDate)} - ${_shortFormat.format(toDate)}',
            icon: Icons.calendar_today,
          ),
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: AppColors.white.withValues(alpha: 0.6),
                size: 12.sp,
              ),
              SizedBox(width: 4.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: AppColors.white.withValues(alpha: 0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
