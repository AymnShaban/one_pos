import 'package:easy_localization/easy_localization.dart';

import '../../../invoices_profit/invoice_profit_imports.dart';
import '../../../shared/presentation/widgets/report_period_tiles.dart';
import '../../../shared/presentation/widgets/report_toggle_section.dart';
import '../../data/models/price_type_model.dart';
import '../../../shared/presentation/widgets/report_branch_filter.dart';
import 'price_types_section.dart';

class FilterContentWidget extends StatelessWidget {
  final DateTime fromDate;
  final DateTime toDate;
  final ValueChanged<DateTime> onFromDateChanged;
  final ValueChanged<DateTime> onToDateChanged;
  final bool costZero;
  final bool costEqualsSale;
  final bool costGreaterThanSale;
  final bool showReturns;
  final bool hideClient;
  final bool clientBranch;
  final ValueChanged<bool> onCostZeroChanged;
  final ValueChanged<bool> onCostEqualsSaleChanged;
  final ValueChanged<bool> onCostGreaterThanSaleChanged;
  final ValueChanged<bool> onShowReturnsChanged;
  final ValueChanged<bool> onHideClientChanged;
  final ValueChanged<bool> onClientBranchChanged;
  final PriceTypeModel salePrice;
  final PriceTypeModel costPrice;
  final ValueChanged<PriceTypeModel> onSalePriceChanged;
  final ValueChanged<PriceTypeModel> onCostPriceChanged;
  final bool isLoading;

  const FilterContentWidget({
    super.key,
    required this.fromDate,
    required this.toDate,
    required this.onFromDateChanged,
    required this.onToDateChanged,
    required this.costZero,
    required this.costEqualsSale,
    required this.costGreaterThanSale,
    required this.showReturns,
    required this.hideClient,
    required this.clientBranch,
    required this.onCostZeroChanged,
    required this.onCostEqualsSaleChanged,
    required this.onCostGreaterThanSaleChanged,
    required this.onShowReturnsChanged,
    required this.onHideClientChanged,
    required this.onClientBranchChanged,
    required this.salePrice,
    required this.costPrice,
    required this.onSalePriceChanged,
    required this.onCostPriceChanged,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      FilterSectionLabel(title: "period".tr()),
      SizedBox(height: 8.h),
      ReportPeriodTiles(
        fromDate: fromDate,
        toDate: toDate,
        onFromDateChanged: onFromDateChanged,
        onToDateChanged: onToDateChanged,
      ),
      SizedBox(height: 12.h),
      PriceTypesSectionWidget(
        salePrice: salePrice,
        costPrice: costPrice,
        onSalePriceChanged: onSalePriceChanged,
        onCostPriceChanged: onCostPriceChanged,
        isLoading: isLoading,
      ),
      SizedBox(height: 12.h),
      ReportBranchFilter(enabled: !isLoading),
      SizedBox(height: 12.h),
      ReportToggleSection(
        title: "display_options".tr(),
        enabled: !isLoading,
        options: [
          ToggleOption(
            title: "show_returns".tr(),
            value: showReturns,
            onChanged: onShowReturnsChanged,
          ),
          ToggleOption(
            title: "without_customer".tr(),
            value: hideClient,
            onChanged: onHideClientChanged,
          ),
          ToggleOption(
            title: "customer_branch".tr(),
            value: clientBranch,
            onChanged: onClientBranchChanged,
          ),
        ],
      ),
      SizedBox(height: 12.h),
      ReportToggleSection(
        title: "cost_filters".tr(),
        enabled: !isLoading,
        options: [
          ToggleOption(
            title: "filter_cost_zero".tr(),
            value: costZero,
            onChanged: onCostZeroChanged,
          ),
          ToggleOption(
            title: "filter_cost_equals_sale".tr(),
            value: costEqualsSale,
            onChanged: onCostEqualsSaleChanged,
          ),
          ToggleOption(
            title: "filter_cost_bigger_sale".tr(),
            value: costGreaterThanSale,
            onChanged: onCostGreaterThanSaleChanged,
          ),
        ],
      ),
    ];
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
      itemCount: items.length,
      itemBuilder: (_, index) => items[index],
    );
  }
}
