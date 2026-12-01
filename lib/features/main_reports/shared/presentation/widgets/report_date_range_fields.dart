import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/utils/helper.dart';

import '../../../../../core/utils/date_range_bounds.dart';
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
        ReportDateRangeRow(
          fromDate: fromDate,
          toDate: toDate,
          onFromChanged: onFromChanged,
          onToChanged: onToChanged,
        ),
      ],
    );
  }
}

class ReportDateRangeRow extends StatelessWidget {
  const ReportDateRangeRow({
    super.key,
    required this.fromDate,
    required this.toDate,
    required this.onFromChanged,
    required this.onToChanged,
    this.firstDate,
    this.lastDate,
    this.fromLabel,
    this.toLabel,
    this.formatter,
  });

  final DateTime fromDate;
  final DateTime toDate;
  final ValueChanged<DateTime> onFromChanged;
  final ValueChanged<DateTime> onToChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? fromLabel;
  final String? toLabel;
  final String Function(DateTime date)? formatter;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ReportDateField(
            label: fromLabel ?? 'from'.tr(),
            date: fromDate,
            onChanged: onFromChanged,
            formatter: formatter,
            firstDate: firstDate,
            lastDate: DateRangeBounds.lastForFrom(
              to: toDate,
              lastDate: lastDate,
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: ReportDateField(
            label: toLabel ?? 'to'.tr(),
            date: toDate,
            onChanged: onToChanged,
            formatter: formatter,
            firstDate: DateRangeBounds.firstForTo(
              from: fromDate,
              firstDate: firstDate,
            ),
            lastDate: lastDate,
          ),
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
    this.firstDate,
    this.lastDate,
    this.formatter,
  });

  final String label;
  final DateTime date;
  final ValueChanged<DateTime> onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String Function(DateTime date)? formatter;

  Future<void> _pickDate(BuildContext context) async {
    final picked = await AppDatePicker.show(
      context: context,
      initialDate: date,
      firstDate: firstDate,
      lastDate: lastDate,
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
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.sp,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 4.h),
        InkWell(
          onTap: () => _pickDate(context),
          borderRadius: BorderRadius.circular(8.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 11.h),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today, color: AppColors.blue, size: 16.sp),
                SizedBox(width: 6.w),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      (formatter ?? ReportFormatters.date)(date),
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w500,
                      ),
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
