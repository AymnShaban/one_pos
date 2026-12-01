import 'package:easy_localization/easy_localization.dart';

import '../../invoice_profit_imports.dart';

class InvoiceProfitCard extends StatefulWidget {
  final InvoiceProfitItem invoice;

  const InvoiceProfitCard({super.key, required this.invoice});

  @override
  State<InvoiceProfitCard> createState() => _InvoiceProfitCardState();
}

class _InvoiceProfitCardState extends State<InvoiceProfitCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final inv = widget.invoice;
    final isLoss = inv.benifit < 0 || inv.finalProfit < 0;

    return Container(
      margin: EdgeInsets.only(top: 10.h),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: isLoss ? const Color(0xFFF3CBC6) : AppColors.line,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: InvoiceProfitCardHeader(invoice: inv, isLoss: isLoss),
          ),
          ReportExpandableDetails(
            isOpen: _open,
            children: _open ? _buildDetails(inv) : const [],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDetails(InvoiceProfitItem inv) {
    String fmt(double v) => formatNumber(v, decimals: 3);
    return [
      _row("customer_name", inv.acName),
      _row("total", fmt(inv.total)),
      _row("discount", fmt(inv.disc)),
      _row("extra", fmt(inv.extra)),
      _row("cost", fmt(inv.cost)),
      _row("net_value", fmt(inv.netValue)),
      _row(
        "net_profit",
        fmt(inv.finalProfit),
        color: inv.finalProfit < 0 ? AppColors.red : AppColors.teal,
      ),
      _row("cost_profit_percentage", inv.costProfitsPercentage),
      if (inv.isReturn) _row("return", "yes".tr(), color: AppColors.red),
    ];
  }

  Widget _row(String key, String value, {Color? color}) {
    return ReportDetailRow(
      name: key.tr(),
      value: value,
      valueColor: color ?? AppColors.textDark,
    );
  }
}

class InvoiceProfitCardHeader extends StatelessWidget {
  final InvoiceProfitItem invoice;
  final bool isLoss;

  const InvoiceProfitCardHeader({
    super.key,
    required this.invoice,
    required this.isLoss,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isLoss ? AppColors.red : AppColors.teal;
    final titleStyle = TextStyle(
      fontSize: 13.sp,
      fontWeight: FontWeight.bold,
      color: AppColors.brandDark,
    );
    return Padding(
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
                        "${'bill_no'.tr()} #${invoice.blNo}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: titleStyle,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 10.sp,
                      color: AppColors.textMuted,
                    ),
                    SizedBox(width: 3.w),
                    Flexible(
                      child: Text(
                        invoice.dateDisplay,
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
                SizedBox(height: 4.h),
                Text(invoice.billType, style: titleStyle),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: isLoss ? AppColors.redBg : AppColors.tealBg,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isLoss ? Icons.trending_down : Icons.trending_up,
                      size: 12.sp,
                      color: accent,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      formatNumber(invoice.benifit, decimals: 3),
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                formatNumber(invoice.total, decimals: 3),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14.sp,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
