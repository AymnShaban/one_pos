import 'package:easy_localization/easy_localization.dart';

import '../../../shared/presentation/widgets/report_filter_entry_widgets.dart';
import '../../../shared/presentation/widgets/report_period_tiles.dart';
import '../../../invoices_profit/presentation/widgets/shared_lookup_filter_fields.dart';
import '../../../invoices_profit/presentation/widgets/shared_lookup_pickers.dart';
import '../../receipts_and_payments_movement_report_import.dart';
import 'voucher_lookup_fields.dart';
import 'voucher_lookup_pickers.dart';

class VouchersBasicFiltersForm extends StatelessWidget {
  final DateTime fromDate;
  final DateTime toDate;
  final String exchangeRate;
  final ValueChanged<DateTime> onFromDateChanged;
  final ValueChanged<DateTime> onToDateChanged;
  final VoidCallback onAdvancedTap;

  const VouchersBasicFiltersForm({
    super.key,
    required this.fromDate,
    required this.toDate,
    required this.exchangeRate,
    required this.onFromDateChanged,
    required this.onToDateChanged,
    required this.onAdvancedTap,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilterSectionLabel(title: "period".tr()),
          ReportPeriodTiles(
            fromDate: fromDate,
            toDate: toDate,
            onFromDateChanged: onFromDateChanged,
            onToDateChanged: onToDateChanged,
          ),
          SizedBox(height: 10.h),
          PairedFilterRow(
            start: ReceivedFromFilterField(
              onTap: () => showReceivedFromLookupPicker(context),
            ),
            end: DeliveredToFilterField(
              onTap: () => showDeliveredToLookupPicker(context),
            ),
          ),
          PairedFilterRow(
            start: EmployeeFilterField(
              onTap: () => showEmployeeLookupPicker(context),
            ),
            end: CostCenterFilterField(
              onTap: () => showCostCenterLookupPicker(context),
            ),
          ),
          PairedFilterRow(
            start: CurrencyFilterField(
              trailingIcon: Icons.keyboard_arrow_down,
              onTap: () =>
                  showCurrencyLookupPicker(context, includeExchangeRate: false),
            ),
            end: FilterFieldTile(
              label: "exchange_rate".tr(),
              value: exchangeRate,
            ),
          ),
          BranchFilterField(
            trailingIcon: Icons.keyboard_arrow_down,
            onTap: () => showBranchLookupPicker(context),
          ),
          SizedBox(height: 14.h),
          ReportSourceFilterField(
            onTap: () => showReportSourceLookupPicker(context),
          ),
          SizedBox(height: 14.h),
          AdvancedFilterEntryTile(onTap: onAdvancedTap),
        ],
      ),
    );
  }
}
