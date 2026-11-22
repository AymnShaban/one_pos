import 'package:easy_localization/easy_localization.dart';
import '../../item_movement_balance_import.dart';

class ItemMovementBalanceDetailsScreen extends StatefulWidget {
  final ItemMovementBalanceResponseModel reportData;
  final DateTime fromDate;
  final DateTime toDate;

  const ItemMovementBalanceDetailsScreen({
    super.key,
    required this.reportData,
    required this.fromDate,
    required this.toDate,
  });

  @override
  State<ItemMovementBalanceDetailsScreen> createState() =>
      _ItemMovementBalanceDetailsScreenState();
}

class _ItemMovementBalanceDetailsScreenState
    extends State<ItemMovementBalanceDetailsScreen> {
  late ItemMovementBalanceTotals _totals;

  @override
  void initState() {
    super.initState();
    _totals = ItemMovementBalanceTotals.fromRows(widget.reportData.rows);
  }

  @override
  void didUpdateWidget(covariant ItemMovementBalanceDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reportData != widget.reportData) {
      _totals = ItemMovementBalanceTotals.fromRows(widget.reportData.rows);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.reportData.rows;
    final dateRange =
        ReportFormatters.dateRange(widget.fromDate, widget.toDate);

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: GradientAppBar(
        title: 'item_movement_balance_report'.tr(),
        subtitle: dateRange,
        onBack: () => Navigator.of(context).maybePop(),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 10.h),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                BalanceSummaryHeader(
                  dateRange: dateRange,
                  itemsCount: _totals.itemsCount,
                ),
                BalanceKpis(totals: _totals),
                SizedBox(height: 16.h),
                BalanceSectionHeader(itemsCount: _totals.itemsCount),
              ]),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = rows[index];
                  if (item.isGroupHeader) {
                    return BalanceGroupHeaderCard(item: item);
                  }
                  return BalanceItemCard(item: item, index: index);
                },
                childCount: rows.length,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BalanceBottomBar(
        closingBalance: _totals.closing,
        netMovement: _totals.netMovement,
      ),
    );
  }
}
