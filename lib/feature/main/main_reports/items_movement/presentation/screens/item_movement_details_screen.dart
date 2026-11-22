import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/widgets/state_views/state_views.dart';
import '../../items_movement_import.dart';

class ItemMovementDetailsScreen extends StatefulWidget {
  final ItemMovementResponseModel reportData;
  final DateTime fromDate;
  final DateTime toDate;

  const ItemMovementDetailsScreen({
    super.key,
    required this.reportData,
    required this.fromDate,
    required this.toDate,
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
    final dateRange =
        ReportFormatters.dateRange(widget.fromDate, widget.toDate);

    return Scaffold(
      backgroundColor: AppColors.slateBg,
      appBar: GradientAppBar(
        title: 'item_movement_report'.tr(),
        subtitle: dateRange,
        onBack: () => Navigator.of(context).maybePop(),
        accentIcon: Container(
          width: 34.w,
          height: 34.h,
          decoration: BoxDecoration(
            color: AppColors.blue,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(
            Icons.inventory_2,
            color: AppColors.whiteColor,
            size: 16.sp,
          ),
        ),
        actions: [
          AppBarIconButton(
            icon: Icons.print,
            onTap: () {},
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
                      ItemMovementSectionHeader(itemsCount: items.length),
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
      bottomNavigationBar: ItemMovementNetMovementBar(netBalance: _totals.net),
    );
  }
}
