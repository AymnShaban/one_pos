import 'package:easy_localization/easy_localization.dart';

import '../../invoice_profit_imports.dart';
import '../../../shared/presentation/widgets/report_filter_entry_widgets.dart';
import '../widgets/report_option_controls.dart';

class InvoiceProfitAdvancedFiltersScreen extends StatefulWidget {
  final String initialViewMode;
  final String initialSortBy;
  final String initialGroupBy;
  final bool initialShowRemaining;
  final bool initialZeroInvoices;
  final bool initialCostFromLastPurchase;
  final bool initialFreeCost;
  final bool initialShowPaid;
  final bool initialShowClientBranch;
  final bool initialTotalWeight;
  final bool initialHideDiscount;
  final bool initialTotalReps;
  final double initialDiscountPercent;

  const InvoiceProfitAdvancedFiltersScreen({
    super.key,
    required this.initialViewMode,
    required this.initialSortBy,
    required this.initialGroupBy,
    this.initialShowRemaining = false,
    this.initialZeroInvoices = false,
    this.initialCostFromLastPurchase = false,
    this.initialFreeCost = false,
    this.initialShowPaid = true,
    this.initialShowClientBranch = false,
    this.initialTotalWeight = false,
    this.initialHideDiscount = false,
    this.initialTotalReps = false,
    this.initialDiscountPercent = 0.0,
  });

  @override
  State<InvoiceProfitAdvancedFiltersScreen> createState() =>
      _InvoiceProfitAdvancedFiltersScreenState();
}

class _InvoiceProfitAdvancedFiltersScreenState
    extends State<InvoiceProfitAdvancedFiltersScreen> {
  static const Map<String, String> _viewModes = {
    'analytical': 'analytical',
    'monthly': 'monthly',
    'daily': 'daily',
    'weekly': 'weekly',
  };

  static const Map<String, String> _sortOptions = {
    'date': 'date',
    'invoice_number': 'invoice_number',
    'customer': 'customer',
  };

  static const Map<String, String> _groupOptions = {
    'pattern': 'pattern',
    'customer': 'group_customer',
    'date': 'group_date',
  };

  final TextEditingController _discountController = TextEditingController();

  late String viewMode;
  late String sortBy;
  late String groupBy;
  late final Map<String, bool> _flags;

  @override
  void initState() {
    super.initState();
    viewMode = widget.initialViewMode;
    sortBy = widget.initialSortBy;
    groupBy = widget.initialGroupBy;
    _flags = {
      'showRemaining': widget.initialShowRemaining,
      'zeroInvoices': widget.initialZeroInvoices,
      'costFromLastPurchase': widget.initialCostFromLastPurchase,
      'freeCost': widget.initialFreeCost,
      'showPaid': widget.initialShowPaid,
      'showClientBranch': widget.initialShowClientBranch,
      'totalWeight': widget.initialTotalWeight,
      'hideDiscount': widget.initialHideDiscount,
      'totalReps': widget.initialTotalReps,
    };
    _discountController.text = widget.initialDiscountPercent.toString();
  }

  @override
  void dispose() {
    _discountController.dispose();
    super.dispose();
  }

  static const Map<String, String> _flagLabels = {
    'showRemaining': 'show_remaining',
    'zeroInvoices': 'zero_invoices',
    'costFromLastPurchase': 'cost_from_last_purchase',
    'freeCost': 'free_cost',
    'showPaid': 'show_paid',
    'showClientBranch': 'show_client_branch',
    'totalWeight': 'total_weight',
    'hideDiscount': 'hide_discount',
    'totalReps': 'total_reps',
  };

  void _returnResult() {
    Navigator.of(context).pop({
      'viewMode': viewMode,
      'sortBy': sortBy,
      'groupBy': groupBy,
      ..._flags,
      'discountPercent': double.tryParse(_discountController.text) ?? 0.0,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: ReportAppBar(
        title: "advanced_filter".tr(),
        subtitle: "report_options_and_views".tr(),
        icon: Icons.receipt_long,
        accentColor: AppColors.orange,
        onBack: _returnResult,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FilterSectionLabel(title: "report_options".tr()),
            FilterOptionsCard(
              child: Column(
                children: [
                  Wrap(
                    spacing: 15.w,
                    runSpacing: 10.h,
                    children: _flagLabels.entries
                        .map(
                          (entry) => ReportOptionCheckbox(
                            label: entry.value.tr(),
                            value: _flags[entry.key]!,
                            onChanged: (v) =>
                                setState(() => _flags[entry.key] = v),
                          ),
                        )
                        .toList(),
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    child: TextField(
                      controller: _discountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: "discount_percent".tr(),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            FilterSectionLabel(title: "view_controls".tr()),
            FilterOptionsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RadioOptionGroup(
                    title: "view_mode".tr(),
                    options: _viewModes,
                    groupValue: viewMode,
                    onChanged: (v) => setState(() => viewMode = v),
                  ),
                  const OptionsDivider(),
                  RadioOptionGroup(
                    title: "sort_by".tr(),
                    options: _sortOptions,
                    groupValue: sortBy,
                    onChanged: (v) => setState(() => sortBy = v),
                  ),
                  const OptionsDivider(),
                  RadioOptionGroup(
                    title: "group_by".tr(),
                    options: _groupOptions,
                    groupValue: groupBy,
                    onChanged: (v) => setState(() => groupBy = v),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: FilterBottomBar(
        primaryLabel: "apply".tr(),
        secondaryLabel: "back".tr(),
        onSecondary: _returnResult,
        onPrimary: _returnResult,
      ),
    );
  }
}
