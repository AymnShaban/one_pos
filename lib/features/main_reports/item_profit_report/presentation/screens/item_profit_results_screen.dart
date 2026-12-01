import 'package:easy_localization/easy_localization.dart';

import '../../item_profit_import.dart';
import '../widgets/results/item_profit_bill_card.dart';
import '../../../../document_printing/document_printing_imports.dart'
    show DocumentPrintActions, DocumentReportFilters;
import '../../../shared/printing/report_print_helpers.dart';
import '../printing/item_profit_print_job.dart';

class ItemProfitResultsScreen extends StatefulWidget {
  final ItemProfitResponseModel reportData;
  final DocumentReportFilters? filters;
  final bool autoPrint;

  const ItemProfitResultsScreen({
    super.key,
    required this.reportData,
    this.filters,
    this.autoPrint = false,
  });

  @override
  State<ItemProfitResultsScreen> createState() =>
      _ItemProfitResultsScreenState();
}

class _ItemProfitResultsScreenState extends State<ItemProfitResultsScreen> {
  late List<BillModel> _bills;

  @override
  void initState() {
    super.initState();
    _bills = _collectBills(widget.reportData);
  }

  @override
  void didUpdateWidget(covariant ItemProfitResultsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reportData != widget.reportData) {
      _bills = _collectBills(widget.reportData);
    }
  }

  static List<BillModel> _collectBills(ItemProfitResponseModel data) => [
    for (final branch in data.branchGroups) ...branch.bills,
  ];

  static String _formatDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return value;
    return "${date.year.toString().padLeft(4, '0')}/"
        "${date.month.toString().padLeft(2, '0')}/"
        "${date.day.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.reportData;
    final dateRange =
        "${_formatDate(data.startDate)} ${'to'.tr()} ${_formatDate(data.endDate)}";
    final billsCount = "${_bills.length} ${'bills'.tr()}";

    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: ReportAppBar(
        title: "item_profit_results".tr(),
        subtitle: dateRange,
        icon: Icons.inventory_2,
        actions: [
          DocumentPrintActions(
            autoPrint: widget.autoPrint,
            jobFactory: (c) => ItemProfitPrintJob.build(
              ReportPrintHelpers.context(c),
              report: data,
              filters:
                  widget.filters ??
                  DocumentReportFilters(
                    fromDate:
                        DateTime.tryParse(data.startDate) ?? DateTime.now(),
                    toDate: DateTime.tryParse(data.endDate) ?? DateTime.now(),
                  ),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReportInfoBar(leading: dateRange, badge: billsCount),
                  _ItemProfitKpis(data: data),
                  SizedBox(height: 16.h),
                  ReportListHeader(title: "bills".tr(), trailing: billsCount),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
            sliver: SliverList.builder(
              itemCount: _bills.length,
              itemBuilder: (_, index) =>
                  ItemProfitBillCard(bill: _bills[index]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ReportSummaryBar(
        label: "total_profit".tr(),
        trailing: ReportSummaryValue(
          formatNumber(data.totalProfit, decimals: 3),
          color: ReportNetMovementBar.positiveColor,
        ),
      ),
    );
  }
}

class _ItemProfitKpis extends StatelessWidget {
  const _ItemProfitKpis({required this.data});

  final ItemProfitResponseModel data;

  @override
  Widget build(BuildContext context) {
    return KpiGrid(
      items: [
        KpiItem(
          label: "total_value".tr(),
          value: formatNumber(data.totalValue, decimals: 3),
        ),
        KpiItem(
          label: "total_cost".tr(),
          value: formatNumber(data.totalCost, decimals: 3),
        ),
        KpiItem(
          label: "total_qty".tr(),
          value: formatNumber(data.totalQty, decimals: 3),
        ),
        KpiItem(
          label: "total_profit".tr(),
          value: formatNumber(data.totalProfit, decimals: 3),
          valueColor: AppColors.teal,
        ),
      ],
    );
  }
}
