import 'package:easy_localization/easy_localization.dart' hide TextDirection;

import '../../utils/helper.dart';

class AppDatePickerTodayFrame extends StatelessWidget {
  const AppDatePickerTodayFrame({
    super.key,
    required this.child,
    required this.firstDate,
    required this.lastDate,
  });

  final Widget child;

  final DateTime firstDate;

  final DateTime lastDate;

  static bool allows(DateTime today, DateTime firstDate, DateTime lastDate) {
    final day = DateUtils.dateOnly(today);
    return !day.isBefore(DateUtils.dateOnly(firstDate)) &&
        !day.isAfter(DateUtils.dateOnly(lastDate));
  }

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final enabled = allows(today, firstDate, lastDate);
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            child,
            Transform.translate(
              offset: const Offset(0, -12),
              child: FilledButton.icon(
                key: const ValueKey('app_date_picker_today'),
                onPressed: enabled
                    ? () => Navigator.of(context).pop(today)
                    : null,
                icon: Icon(Icons.today_rounded, size: 18.sp),
                label: Text(
                  'date_picker.today'.tr(),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.whiteColor,
                  foregroundColor: AppColors.mainAppColor,
                  disabledBackgroundColor: AppColors.whiteColor.withValues(
                    alpha: 0.7,
                  ),
                  elevation: 3,
                  shadowColor: Colors.black26,
                  padding: EdgeInsets.symmetric(
                    horizontal: 22.w,
                    vertical: 12.h,
                  ),
                  shape: const StadiumBorder(
                    side: BorderSide(color: AppColors.mainAppColor),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
