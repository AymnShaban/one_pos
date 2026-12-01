import 'package:easy_localization/easy_localization.dart';

import '../../../../core/utils/helper.dart';
import '../../data/models/customer_account_response_model.dart';
import 'statement_formatters.dart';

class StatementTransactionDetails extends StatelessWidget {
  const StatementTransactionDetails({
    super.key,
    required this.item,
    required this.entry,
  });

  final CustomerAccountStatementItemModel item;
  final StatementEntry entry;

  @override
  Widget build(BuildContext context) {
    final balanceColor = statementSignColor(entry.balance);
    final notes = item.notes;
    return Container(
      width: double.infinity,
      color: AppColors.backgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          StatementDetailRow(
            icon: Icons.receipt_long,
            label: 'doc_no'.tr(),
            value: item.document ?? '-',
            iconColor: AppColors.blue,
          ),
          StatementDetailRow(
            icon: Icons.calendar_today,
            label: 'date'.tr(),
            value: entry.dateText ?? '-',
            iconColor: AppColors.orange,
          ),
          if (entry.isDebit)
            StatementDetailRow(
              icon: Icons.arrow_downward,
              label: 'debit'.tr(),
              value: StatementFormatters.currency(entry.debit),
              iconColor: AppColors.red,
              valueColor: AppColors.red,
            ),
          if (entry.isCredit)
            StatementDetailRow(
              icon: Icons.arrow_upward,
              label: 'credit'.tr(),
              value: StatementFormatters.currency(entry.credit),
              iconColor: AppColors.green,
              valueColor: AppColors.green,
            ),
          StatementDetailRow(
            icon: Icons.account_balance,
            label: 'balance'.tr(),
            value: StatementFormatters.currency(entry.balance),
            iconColor: balanceColor,
            valueColor: balanceColor,
          ),
          if (notes != null && notes.isNotEmpty && !notes.contains('الرصيد'))
            StatementDetailRow(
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

class StatementTwoLineText extends StatelessWidget {
  const StatementTwoLineText({
    super.key,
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

class StatementDetailRow extends StatelessWidget {
  const StatementDetailRow({
    super.key,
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
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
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
