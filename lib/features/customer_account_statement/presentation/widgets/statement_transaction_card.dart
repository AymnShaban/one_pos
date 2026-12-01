import 'package:easy_localization/easy_localization.dart';

import '../../../../core/utils/helper.dart';
import '../../data/models/customer_account_response_model.dart';
import 'statement_formatters.dart';
import 'statement_transaction_details.dart';

class StatementTransactionCard extends StatefulWidget {
  const StatementTransactionCard({super.key, required this.item});

  final CustomerAccountStatementItemModel item;

  @override
  State<StatementTransactionCard> createState() =>
      _StatementTransactionCardState();
}

class _StatementTransactionCardState extends State<StatementTransactionCard> {
  bool _open = false;
  late StatementEntry _entry;

  @override
  void initState() {
    super.initState();
    _entry = StatementEntry.fromItem(widget.item);
  }

  @override
  void didUpdateWidget(covariant StatementTransactionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item != widget.item) {
      _entry = StatementEntry.fromItem(widget.item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isDebit = _entry.isDebit;
    final isCredit = _entry.isCredit;
    final isOpeningBalance =
        item.notes?.contains('الرصــــيد الســــابق') ?? false;
    final accent = isDebit
        ? AppColors.red
        : (isCredit ? AppColors.green : AppColors.blue);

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
                      color: isDebit
                          ? AppColors.redBg
                          : (isCredit ? AppColors.greenBg : AppColors.blueBg),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      isDebit
                          ? Icons.arrow_downward
                          : (isCredit ? Icons.arrow_upward : Icons.remove),
                      color: accent,
                      size: 18.sp,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    flex: 4,
                    child: StatementTwoLineText(
                      title: isOpeningBalance
                          ? 'opening_balance'.tr()
                          : (item.document ?? '-'),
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
                    child: StatementTwoLineText(
                      title: isDebit
                          ? StatementFormatters.currency(_entry.debit)
                          : (isCredit
                                ? StatementFormatters.currency(_entry.credit)
                                : '-'),
                      subtitle: _entry.dateText ?? '',
                      titleStyle: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: isDebit
                            ? AppColors.red
                            : (isCredit
                                  ? AppColors.green
                                  : AppColors.textMuted),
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
                  ? StatementTransactionDetails(item: item, entry: _entry)
                  : const SizedBox(width: double.infinity, height: 0),
            ),
          ],
        ),
      ),
    );
  }
}
