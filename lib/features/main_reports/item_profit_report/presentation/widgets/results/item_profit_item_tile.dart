import 'package:easy_localization/easy_localization.dart';

import '../../../item_profit_import.dart';

class ItemProfitItemTile extends StatefulWidget {
  const ItemProfitItemTile({super.key, required this.item});

  final ItemProfitItemModel item;

  @override
  State<ItemProfitItemTile> createState() => _ItemProfitItemTileState();
}

class _ItemProfitItemTileState extends State<ItemProfitItemTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Container(
      margin: EdgeInsets.only(bottom: 6.h),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
              child: Row(
                children: [
                  Expanded(child: _ItemSummary(item: item)),
                  Text(
                    formatNumber(item.profit, decimals: 3),
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: item.profit > 0 ? AppColors.teal : AppColors.red,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ReportExpandableDetails(
            isOpen: _open,
            children: [
              ReportDetailRow(
                name: 'cost_price'.tr(),
                value: formatNumber(item.costPrice, decimals: 3),
              ),
              ReportDetailRow(
                name: 'discount'.tr(),
                value: formatNumber(item.discount, decimals: 3),
              ),
              ReportDetailRow(
                name: 'total'.tr(),
                value: formatNumber(item.total, decimals: 3),
              ),
              if (item.notes.isNotEmpty)
                ReportDetailRow(
                  name: 'notes'.tr(),
                  value: item.notes,
                  wrapValue: true,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ItemSummary extends StatelessWidget {
  const _ItemSummary({required this.item});

  final ItemProfitItemModel item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.matName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 2.h),
        Text(
          "${item.qty.toStringAsFixed(3)} ${item.unit} × ${item.price.toStringAsFixed(3)}",
          style: TextStyle(fontSize: 10.sp, color: AppColors.textMuted),
        ),
      ],
    );
  }
}
