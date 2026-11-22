import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/helper/helper.dart';
import '../../data/models/customer_account_response_model.dart';
import 'statement_results_widgets.dart';

class StatementTransactionCard extends StatefulWidget {
  const StatementTransactionCard({super.key, required this.item});

  final CustomerAccountStatementItemModel item;

  @override
  State<StatementTransactionCard> createState() => _StatementTransactionCardState();
}

class _StatementTransactionCardState extends State<StatementTransactionCard> {
  bool _open = false;
  late double _debit;
  late double _credit;
  late double _balance;
  late DateTime? _date;

  @override
  void initState() {
    super.initState();
    _parseItem();
  }

  @override
  void didUpdateWidget(covariant StatementTransactionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item != widget.item) _parseItem();
  }

  void _parseItem() {
    final item = widget.item;
    _debit = StatementFormatters.amount(item.debit);
    _credit = StatementFormatters.amount(item.credit);
    _balance = StatementFormatters.amount(item.balance);
    _date = StatementFormatters.parseDate(item.date);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isDebit = _debit > 0;
    final isCredit = _credit > 0;
    final isOpeningBalance = item.notes?.contains('الرصــــيد الســــابق') ?? false;
    final accent = isDebit ? AppColors.red : (isCredit ? AppColors.green : AppColors.blue);
    final dateText = _date != null ? StatementFormatters.date(_date!) : null;

    return GestureDetector(
      onTap: () => setState(() => _open = !_open),
      child: Container(
        margin: EdgeInsets.only(top: 8.h),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 12.h),
              child: Row(
                children: [
                  Container(
                    width: 30.w,
                    height: 30.h,
                    decoration: BoxDecoration(
                      color: isDebit ? AppColors.redBg : (isCredit ? AppColors.greenBg : AppColors.blueBg),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      isDebit ? Icons.arrow_downward : (isCredit ? Icons.arrow_upward : Icons.remove),
                      color: accent,
                      size: 18.sp,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    flex: 4,
                    child: _TwoLineText(
                      title: isOpeningBalance ? 'الرصيد الافتتاحي' : (item.document ?? '-'),
                      subtitle: isOpeningBalance ? '' : (item.notes ?? ''),
                      titleStyle: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                      alignment: CrossAxisAlignment.start,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: _TwoLineText(
                      title: isDebit
                          ? StatementFormatters.currency(_debit)
                          : (isCredit ? StatementFormatters.currency(_credit) : '-'),
                      subtitle: dateText ?? '',
                      titleStyle: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: isDebit ? AppColors.red : (isCredit ? AppColors.green : AppColors.textMuted),
                      ),
                      alignment: CrossAxisAlignment.end,
                    ),
                  ),
                  Icon(
                    _open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    size: 24.w,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              child: _open
                  ? _buildDetails(item, dateText)
                  : const SizedBox(width: double.infinity, height: 0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetails(CustomerAccountStatementItemModel item, String? dateText) {
    final balanceColor = _balance >= 0 ? AppColors.green : AppColors.red;
    final notes = item.notes;
    return Container(
      width: double.infinity,
      color: AppColors.backgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          _DetailRow(
            icon: Icons.receipt_long,
            label: 'doc_no'.tr(),
            value: item.document ?? '-',
            iconColor: AppColors.blue,
          ),
          _DetailRow(
            icon: Icons.calendar_today,
            label: 'date'.tr(),
            value: dateText ?? '-',
            iconColor: AppColors.orange,
          ),
          if (_debit > 0)
            _DetailRow(
              icon: Icons.arrow_downward,
              label: 'debit'.tr(),
              value: StatementFormatters.currency(_debit),
              iconColor: AppColors.red,
              valueColor: AppColors.red,
            ),
          if (_credit > 0)
            _DetailRow(
              icon: Icons.arrow_upward,
              label: 'credit'.tr(),
              value: StatementFormatters.currency(_credit),
              iconColor: AppColors.green,
              valueColor: AppColors.green,
            ),
          _DetailRow(
            icon: Icons.account_balance,
            label: 'balance'.tr(),
            value: StatementFormatters.currency(_balance),
            iconColor: balanceColor,
            valueColor: balanceColor,
          ),
          if (notes != null && notes.isNotEmpty && !notes.contains('الرصيد'))
            _DetailRow(
              icon: Icons.note,
              label: 'notes'.tr(),
              value: notes,
              iconColor: AppColors.purple,
            ),
        ],
      ),
    );
  }
}

class _TwoLineText extends StatelessWidget {
  const _TwoLineText({
    required this.title,
    required this.subtitle,
    required this.titleStyle,
    required this.alignment,
  });

  final String title;
  final String subtitle;
  final TextStyle titleStyle;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final isStart = alignment == CrossAxisAlignment.start;
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          title,
          style: titleStyle,
          maxLines: isStart ? 1 : null,
          overflow: isStart ? TextOverflow.ellipsis : null,
        ),
        SizedBox(height: 2.h),
        Text(
          subtitle,
          style: TextStyle(fontSize: 11.sp, color: AppColors.textMuted),
          maxLines: isStart ? 1 : null,
          overflow: isStart ? TextOverflow.ellipsis : null,
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Icon(icon, size: 16.sp, color: iconColor),
          ),
          SizedBox(width: 12.w),
          SizedBox(
            width: 80.w,
            child: Text(
              '$label:',
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: AppColors.textDark),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: valueColor ?? AppColors.textDark,
              ),
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
