import 'package:easy_localization/easy_localization.dart' hide TextDirection;

import '../../receipts_and_payments_movement_report_import.dart';

class VoucherMovementCard extends StatefulWidget {
  final EtMovementItem item;

  const VoucherMovementCard({super.key, required this.item});

  @override
  State<VoucherMovementCard> createState() => _VoucherMovementCardState();
}

class _VoucherMovementCardState extends State<VoucherMovementCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final dateFormat = DateFormat('dd/MM/yyyy');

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
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: VoucherMovementCardHeader(
              item: item,
              isOpen: _open,
              formattedDate: dateFormat.format(item.etDate),
            ),
          ),
          ReportExpandableDetails(
            isOpen: _open,
            children: _open ? _buildDetails(item, dateFormat) : const [],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDetails(EtMovementItem item, DateFormat dateFormat) {
    bool has(String? v) => v != null && v.isNotEmpty;
    return [
      _row("voucher_type", item.typeName(context.isArabic)),
      _row("voucher_number", item.etNumber.toString()),
      _row("date", dateFormat.format(item.etDate)),
      _row("account", item.acName),
      _row("balance", formatNumber(item.balance, decimals: 3)),
      if (has(item.chkNum)) _row("check_number", item.chkNum!),
      if (item.chkDate != null)
        _row("due_date", dateFormat.format(item.chkDate!)),
      if (has(item.empName)) _row("rep_name", item.empName!),
      if (has(item.receivedFrom)) _row("received_from", item.receivedFrom!),
      if (has(item.deliveredTo)) _row("delivered_to", item.deliveredTo!),
      if (has(item.coName)) _row("cost_center", item.coName!),
      if (has(item.notes)) _row("notes", item.notes!),
      _row("posted", item.isPost ? "yes".tr() : "no".tr()),
    ];
  }

  Widget _row(String key, String value) {
    return ReportDetailRow(name: key.tr(), value: value, wrapValue: true);
  }
}

class VoucherMovementCardHeader extends StatelessWidget {
  final EtMovementItem item;
  final bool isOpen;
  final String formattedDate;

  const VoucherMovementCardHeader({
    super.key,
    required this.item,
    required this.isOpen,
    required this.formattedDate,
  });

  @override
  Widget build(BuildContext context) {
    final isReceipt = item.isReceipt;
    final accent = isReceipt ? AppColors.teal : AppColors.red;
    final accentBg = isReceipt ? AppColors.tealBg : AppColors.redBg;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 12.h),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.h,
            decoration: BoxDecoration(
              color: accentBg,
              borderRadius: BorderRadius.circular(11.r),
            ),
            child: Icon(
              isReceipt ? Icons.south_west : Icons.north_east,
              color: accent,
              size: 18.sp,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        item.typeName(context.isArabic),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      "#${item.etNumber}",
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                Text(
                  item.acName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.sp, color: AppColors.textMuted),
                ),
                Container(
                  margin: EdgeInsets.only(top: 3.h),
                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: accentBg,
                    borderRadius: BorderRadius.circular(999.r),
                  ),
                  child: Text(
                    isReceipt ? "receipt".tr() : "payment".tr(),
                    style: TextStyle(
                      fontSize: 9.sp,
                      fontWeight: FontWeight.bold,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 130.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.signedAmountText,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                      color: accent,
                    ),
                  ),
                ),
                Text(
                  formattedDate,
                  style: TextStyle(fontSize: 10.sp, color: AppColors.textMuted),
                ),
                Icon(
                  isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  size: 16.sp,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
