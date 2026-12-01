import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/utils/helper.dart';
import '../../../shared/presentation/widgets/report_date_range_fields.dart';
import '../../../shared/presentation/widgets/report_formatters.dart';
import 'branch_profit_filter_card.dart';

class DateRangeSection extends StatelessWidget {
  final DateTime fromDate;
  final DateTime toDate;
  final ValueChanged<DateTime> onFromDateChanged;
  final ValueChanged<DateTime> onToDateChanged;

  const DateRangeSection({
    super.key,
    required this.fromDate,
    required this.toDate,
    required this.onFromDateChanged,
    required this.onToDateChanged,
  });

  @override
  Widget build(BuildContext context) {
    return BranchProfitFilterCard(
      title: 'period'.tr(),
      actions: [
        BranchProfitBadge(text: ReportFormatters.dateRange(fromDate, toDate)),
      ],
      child: ReportDateRangeRow(
        fromDate: fromDate,
        toDate: toDate,
        onFromChanged: onFromDateChanged,
        onToChanged: onToDateChanged,
      ),
    );
  }
}
