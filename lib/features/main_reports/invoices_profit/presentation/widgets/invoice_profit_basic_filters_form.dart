import 'package:easy_localization/easy_localization.dart';

import '../../invoice_profit_imports.dart';
import 'invoice_profit_lookup_fields.dart';
import 'invoice_profit_lookup_pickers.dart';
import '../../../shared/presentation/widgets/report_filter_entry_widgets.dart';
import '../../../shared/presentation/widgets/report_period_tiles.dart';
import 'shared_lookup_filter_fields.dart';
import 'shared_lookup_pickers.dart';

class InvoiceProfitBasicFiltersForm extends StatelessWidget {
  final DateTime fromDate;
  final DateTime toDate;
  final ValueChanged<DateTime> onFromDateChanged;
  final ValueChanged<DateTime> onToDateChanged;
  final VoidCallback onParentAccountTap;
  final VoidCallback onCustomerTap;
  final VoidCallback onBillSourceTap;
  final VoidCallback onAdvancedTap;

  const InvoiceProfitBasicFiltersForm({
    super.key,
    required this.fromDate,
    required this.toDate,
    required this.onFromDateChanged,
    required this.onToDateChanged,
    required this.onParentAccountTap,
    required this.onCustomerTap,
    required this.onBillSourceTap,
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
          FilterSectionLabel(title: "invoice_data".tr()),
          ParentAccountFilterField(onTap: onParentAccountTap),
          SizedBox(height: 10.h),
          CustomerFilterField(onTap: onCustomerTap),
          SizedBox(height: 10.h),
          PairedFilterRow(
            start: EmployeeFilterField(
              onTap: () => showEmployeeLookupPicker(context),
            ),
            end: CostCenterFilterField(
              onTap: () => showCostCenterLookupPicker(context),
            ),
          ),
          FilterSectionLabel(title: "additional_filters".tr()),
          PairedFilterRow(
            start: CurrencyFilterField(
              onTap: () => showCurrencyLookupPicker(context),
            ),
            end: UserFilterField(onTap: () => showUserLookupPicker(context)),
          ),
          SizedBox(height: 10.h),
          PairedFilterRow(
            start: BranchFilterField(
              onTap: () => showBranchLookupPicker(context),
            ),
            end: PayWayFilterField(
              onTap: () => showPayWayLookupPicker(context),
            ),
          ),
          SizedBox(height: 10.h),
          BillSourceFilterField(onTap: onBillSourceTap),
          SizedBox(height: 14.h),
          AdvancedFilterEntryTile(onTap: onAdvancedTap),
        ],
      ),
    );
  }
}
