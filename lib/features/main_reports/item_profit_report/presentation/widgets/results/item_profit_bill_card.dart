import 'package:easy_localization/easy_localization.dart';

import '../../../item_profit_import.dart';
import 'item_profit_item_tile.dart';

class ItemProfitBillCard extends StatefulWidget {
  const ItemProfitBillCard({super.key, required this.bill});

  final BillModel bill;

  @override
  State<ItemProfitBillCard> createState() => _ItemProfitBillCardState();
}

class _ItemProfitBillCardState extends State<ItemProfitBillCard> {
  bool _open = false;

  String get _storageId =>
      'item_profit_bill_open_${widget.bill.billId}_${widget.bill.blNo}';

  @override
  void initState() {
    super.initState();
    final saved = PageStorage.maybeOf(
      context,
    )?.readState(context, identifier: _storageId);
    _open = saved == true;
  }

  void _toggle() {
    setState(() => _open = !_open);
    PageStorage.maybeOf(
      context,
    )?.writeState(context, _open, identifier: _storageId);
  }

  @override
  Widget build(BuildContext context) {
    final bill = widget.bill;
    return Container(
      margin: EdgeInsets.only(top: 10.h),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          GestureDetector(
            onTap: _toggle,
            child: _BillHeader(bill: bill, isOpen: _open),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            child: _open
                ? _BillItems(items: bill.items)
                : const SizedBox(width: double.infinity, height: 0),
          ),
        ],
      ),
    );
  }
}

class _BillHeader extends StatelessWidget {
  const _BillHeader({required this.bill, required this.isOpen});

  final BillModel bill;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF3F6FC),
      padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 12.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        "${'bill_no'.tr()} #${bill.blNo}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.brandDark,
                        ),
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        bill.dateDisplay,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  bill.customerName.isNotEmpty
                      ? bill.customerName
                      : 'without_customer'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.sp, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          _BillTypeChip(isReturn: bill.isReturn),
          SizedBox(width: 8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatNumber(bill.billValue, decimals: 3),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
              ),
              Icon(
                isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                size: 16.w,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BillTypeChip extends StatelessWidget {
  const _BillTypeChip({required this.isReturn});

  final bool isReturn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: AppColors.brandLight,
        borderRadius: BorderRadius.circular(999.r),
      ),
      child: Text(
        isReturn ? 'return'.tr() : 'sale'.tr(),
        style: TextStyle(
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.brandDark,
        ),
      ),
    );
  }
}

class _BillItems extends StatelessWidget {
  const _BillItems({required this.items});

  final List<ItemProfitItemModel> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 10.h),
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
              child: Text(
                "${'items'.tr()} (${items.length})",
                style: TextStyle(fontSize: 10.sp, color: AppColors.textMuted),
              ),
            ),
          ),
          ...items.map((item) => ItemProfitItemTile(item: item)),
        ],
      ),
    );
  }
}
