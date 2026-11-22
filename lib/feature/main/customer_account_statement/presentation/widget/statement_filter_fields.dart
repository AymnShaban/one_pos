import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/helper/helper.dart';

class StatementSectionLabel extends StatelessWidget {
  const StatementSectionLabel({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        title,
        style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: AppColors.textDark),
      ),
    );
  }
}

class StatementDateField extends StatelessWidget {
  const StatementDateField({
    super.key,
    required this.label,
    required this.date,
    required this.onChanged,
  });

  static final DateFormat _format = DateFormat('dd/MM/yyyy');

  final String label;
  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await AppDatePicker.show(context: context, initialDate: date);
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12.sp, color: AppColors.textMuted, fontWeight: FontWeight.w500),
        ),
        SizedBox(height: 4.h),
        InkWell(
          onTap: () => _pick(context),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today, color: AppColors.blue, size: 16.sp),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    _format.format(date),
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

class StatementPeriodSelector extends StatelessWidget {
  const StatementPeriodSelector({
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
    return Row(
      children: [
        Expanded(
          child: StatementDateField(label: 'from'.tr(), date: fromDate, onChanged: onFromChanged),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: StatementDateField(label: 'to'.tr(), date: toDate, onChanged: onToChanged),
        ),
      ],
    );
  }
}

class StatementViewButton extends StatelessWidget {
  const StatementViewButton({super.key, required this.isLoading, required this.onPressed});

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: isLoading ? null : onPressed,
      backgroundColor: isLoading ? AppColors.textMuted : AppColors.blue,
      foregroundColor: AppColors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      icon: isLoading
          ? SizedBox(
              height: 20.h,
              width: 20.w,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white),
            )
          : Icon(Icons.visibility, size: 20.sp),
      label: Text(
        isLoading ? 'loading'.tr() : 'view_statement'.tr(),
        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
      ),
    );
  }
}
