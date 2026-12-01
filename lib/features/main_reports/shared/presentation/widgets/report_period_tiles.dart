import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/utils/date_range_bounds.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/core/widgets/filters/filter_widgets.dart';

class ReportPeriodTiles extends StatelessWidget {
  const ReportPeriodTiles({
    super.key,
    required this.fromDate,
    required this.toDate,
    required this.onFromDateChanged,
    required this.onToDateChanged,
  });

  final DateTime fromDate;
  final DateTime toDate;
  final ValueChanged<DateTime> onFromDateChanged;
  final ValueChanged<DateTime> onToDateChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        DateFieldTile(
          label: 'from_date'.tr(),
          value: fromDate,
          onChanged: onFromDateChanged,
          lastDate: DateRangeBounds.lastForFrom(to: toDate),
        ),
        SizedBox(width: 10.w),
        DateFieldTile(
          label: 'to_date'.tr(),
          value: toDate,
          onChanged: onToDateChanged,
          firstDate: DateRangeBounds.firstForTo(from: fromDate),
        ),
      ],
    );
  }
}
