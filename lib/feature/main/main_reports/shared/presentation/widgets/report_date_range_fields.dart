import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/helper/helper.dart';

import 'report_filter_layout.dart';
import 'report_formatters.dart';

class ReportDateRangeFields extends StatelessWidget {
  const ReportDateRangeFields({
    super.key,
    required this.fromDate,
    required this.toDate,
    required this.onFromChanged,
    required this.onToChanged,
  });

  final DateTime fromDate;
  final DateTime toDate;
  final ValueChanged<DateTime> onFromChanged;
  final ValueChanged<DateTime> onToChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReportFilterSectionLabel('period'.tr()),
        Row(
          children: [
            Expanded(
              child: ReportDateField(
                label: 'from'.tr(),
                date: fromDate,
                onChanged: onFromChanged,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: ReportDateField(
                label: 'to'.tr(),
                date: toDate,
                onChanged: onToChanged,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ReportDateField extends StatelessWidget {
  const ReportDateField({
    super.key,
    required this.label,
    required this.date,
    required this.onChanged,
  });

  final String label;
  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pickDate(BuildContext context) async {
    final picked = await AppDatePicker.show(
      context: context,
      initialDate: date,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 4.h),
        InkWell(
          onTap: () => _pickDate(context),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: AppColors.blue,
                  size: 16.sp,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    ReportFormatters.date(date),
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
