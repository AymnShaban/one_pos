import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/widgets/state_views/state_views.dart';
import '../../items_movement_import.dart';
import '../../../../document_printing/document_printing_imports.dart'
    show DocumentPrintActions, DocumentReportFilters;
import '../../../shared/printing/report_print_helpers.dart';
import '../printing/item_movement_print_job.dart';

class ItemMovementDetailsScreen extends StatefulWidget {
  final ItemMovementResponseModel reportData;
  final DateTime fromDate;
  final DateTime toDate;
  final DocumentReportFilters? filters;
  final bool autoPrint;

  const ItemMovementDetailsScreen({
    super.key,
    required this.reportData,
    required this.fromDate,
    required this.toDate,
    this.filters,
    this.autoPrint = false,
  });

  @override
  State<ItemMovementDetailsScreen> createState() =>
      _ItemMovementDetailsScreenState();
}

class _ItemMovementDetailsScreenState extends State<ItemMovementDetailsScreen> {
  late ItemMovementTotals _totals;

  @override
  void initState() {
    super.initState();
    _totals = ItemMovementTotals.fromItems(widget.reportData.items);
  }

  @override
  void didUpdateWidget(covariant ItemMovementDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reportData != widget.reportData) {
      _totals = ItemMovementTotals.fromItems(widget.reportData.items);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.reportData.items;
    final dateRange = ReportFormatters.dateRange(
      widget.fromDate,
      widget.toDate,
    );

    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: ReportAppBar(
        title: 'item_movement_report'.tr(),
        subtitle: dateRange,
        icon: Icons.inventory_2,
        actions: [
          DocumentPrintActions(
            autoPrint: widget.autoPrint,
            jobFactory: (c) => ItemMovementPrintJob.build(
              ReportPrintHelpers.context(c),
              report: widget.reportData,
              filters:
                  widget.filters ??
                  DocumentReportFilters(
                    fromDate: widget.fromDate,
                    toDate: widget.toDate,
                  ),
            ),
          ),
        ],
      ),
      body: items.isEmpty
          ? AppEmptyView(title: 'no_data_found'.tr())
          : CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 6.h),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      ItemMovementSummaryHeader(
                        dateRange: dateRange,
                        itemsCount: items.length,
                      ),
                      SizedBox(height: 12.h),
                      ItemMovementKpis(
                        itemsCount: items.length,
                        totals: _totals,
                      ),
                      SizedBox(height: 16.h),
                      ReportListHeader(
                        title: 'items_details'.tr(),
                        trailing: '${items.length} ${'items'.tr()}',
                      ),
                    ]),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          ItemMovementItemCard(item: items[index]),
                      childCount: items.length,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 6.h),
                  sliver: SliverToBoxAdapter(
                    child: ItemMovementNetBalanceCard(netBalance: _totals.net),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: ReportNetMovementBar(
        net: _totals.net,
        formattedNet: ReportFormatters.threeDecimals(_totals.net),
      ),
    );
  }
}
