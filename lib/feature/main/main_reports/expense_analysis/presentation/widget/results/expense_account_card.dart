import '../../../expense_analysis_imports.dart';

class ExpenseAccountCard extends StatefulWidget {
  final ExpenseAccountReportModel account;
  final List<String> sortedMonths;
  final List<String> monthLabels;

  const ExpenseAccountCard({
    super.key,
    required this.account,
    required this.sortedMonths,
    required this.monthLabels,
  });

  @override
  State<ExpenseAccountCard> createState() => _ExpenseAccountCardState();
}

class _ExpenseAccountCardState extends State<ExpenseAccountCard> {
  bool _open = false;

  void _toggle() => setState(() => _open = !_open);

  @override
  Widget build(BuildContext context) {
    final account = widget.account;
    final isLoss = account.total < 0;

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
            onTap: _toggle,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 12.h),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          account.accountName,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandDark,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          account.total.toStringAsFixed(2),
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        "${account.total > 0 ? ' ' : ''}${formatNumber(account.total, decimals: 3)}",
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Icon(
                        _open ? Icons.expand_less : Icons.expand_more,
                        color: AppColors.textMuted,
                        size: 20.sp,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            child: _open
                ? _ExpenseMonthlyDetails(
                    account: account,
                    sortedMonths: widget.sortedMonths,
                    monthLabels: widget.monthLabels,
                  )
                : const SizedBox(width: double.infinity, height: 0),
          ),
        ],
      ),
    );
  }
}

class _ExpenseMonthlyDetails extends StatelessWidget {
  final ExpenseAccountReportModel account;
  final List<String> sortedMonths;
  final List<String> monthLabels;

  const _ExpenseMonthlyDetails({
    required this.account,
    required this.sortedMonths,
    required this.monthLabels,
  });

  @override
  Widget build(BuildContext context) {
    final labelStyle = TextStyle(fontSize: 11.5.sp, color: AppColors.textMuted);
    final valueStyle = TextStyle(
      fontSize: 11.5.sp,
      fontWeight: FontWeight.w600,
      color: AppColors.textDark,
    );
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(13.w, 8.h, 13.w, 12.h),
      decoration: const BoxDecoration(
        color: Color(0xFFFAFBFD),
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < sortedMonths.length; i++)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(monthLabels[i], style: labelStyle),
                  Text(
                    formatNumber(
                      account.periodValues[sortedMonths[i]] ?? 0,
                      decimals: 3,
                    ),
                    style: valueStyle,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
