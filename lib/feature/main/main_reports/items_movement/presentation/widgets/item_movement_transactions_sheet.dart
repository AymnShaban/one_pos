import 'package:easy_localization/easy_localization.dart';

import '../../items_movement_import.dart';
import 'item_movement_transaction_tile.dart';

class ItemMovementTransactionsSheet extends StatelessWidget {
  const ItemMovementTransactionsSheet({
    super.key,
    required this.item,
    required this.scrollController,
  });

  final ItemMovementItemModel item;
  final ScrollController scrollController;

  static Future<void> show(BuildContext context, ItemMovementItemModel item) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, scrollController) => ItemMovementTransactionsSheet(
          item: item,
          scrollController: scrollController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        children: [
          Center(
            child: Container(
              margin: EdgeInsets.only(top: 10.h),
              width: 36.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(14.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: AppColors.blueBg,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(
                        Icons.inventory_2,
                        size: 20.sp,
                        color: AppColors.blue,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.materialName,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${item.rows.length} ${'transactions'.tr()}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    Icons.close,
                    size: 22.sp,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1.h, color: AppColors.line),
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: EdgeInsets.all(14.w),
              itemCount: item.rows.length,
              itemBuilder: (context, index) => ItemMovementTransactionTile(
                row: item.rows[index],
                detailed: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
