import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/feature/main/main_reports/shared/shared_imports.dart';

import 'report_date_range_fields.dart';
import 'report_filter_layout.dart';
import 'report_inventory_filter_fields.dart';

class ReportInventoryFiltersSection extends StatelessWidget {
  const ReportInventoryFiltersSection({
    super.key,
    required this.fromDate,
    required this.toDate,
    required this.onFromChanged,
    required this.onToChanged,
    required this.product,
    required this.group,
    required this.store,
    required this.costCenter,
    required this.currency,
    required this.onProductChanged,
    required this.onGroupChanged,
    required this.onStoreChanged,
    required this.onCostCenterChanged,
    required this.onCurrencyChanged,
  });

  final DateTime fromDate;
  final DateTime toDate;
  final ValueChanged<DateTime> onFromChanged;
  final ValueChanged<DateTime> onToChanged;
  final ProductModel? product;
  final GroupModel? group;
  final StoreModel? store;
  final CostCenterModel? costCenter;
  final CurrencyModel? currency;
  final ValueChanged<ProductModel?> onProductChanged;
  final ValueChanged<GroupModel?> onGroupChanged;
  final ValueChanged<StoreModel?> onStoreChanged;
  final ValueChanged<CostCenterModel?> onCostCenterChanged;
  final ValueChanged<CurrencyModel?> onCurrencyChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReportDateRangeFields(
          fromDate: fromDate,
          toDate: toDate,
          onFromChanged: onFromChanged,
          onToChanged: onToChanged,
        ),
        SizedBox(height: 16.h),
        ReportLabeledFilter(
          label: 'product'.tr(),
          child: ReportProductFilterField(
            selected: product,
            onSelected: onProductChanged,
            onClear: () => onProductChanged(null),
          ),
        ),
        SizedBox(height: 16.h),
        ReportTwoColumnRow(
          start: ReportLabeledFilter(
            label: 'group'.tr(),
            child: ReportGroupFilterField(
              selected: group,
              onSelected: onGroupChanged,
              onClear: () => onGroupChanged(null),
            ),
          ),
          end: ReportLabeledFilter(
            label: 'store'.tr(),
            child: ReportStoreFilterField(
              selected: store,
              onSelected: onStoreChanged,
              onClear: () => onStoreChanged(null),
            ),
          ),
        ),
        SizedBox(height: 16.h),
        ReportTwoColumnRow(
          start: ReportLabeledFilter(
            label: 'cost_center'.tr(),
            child: ReportCostCenterFilterField(
              selected: costCenter,
              onSelected: onCostCenterChanged,
              onClear: () => onCostCenterChanged(null),
            ),
          ),
          end: ReportLabeledFilter(
            label: 'currency'.tr(),
            child: ReportCurrencyFilterField(
              selected: currency,
              onSelected: onCurrencyChanged,
              onClear: () => onCurrencyChanged(null),
            ),
          ),
        ),
      ],
    );
  }
}
