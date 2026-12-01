import 'package:easy_localization/easy_localization.dart';

import '../../../../core/utils/helper.dart';
import '../../data/models/customer_account_response_model.dart';

String statementAccountName(
  CustomerAccountStatementResponseModel account,
  bool isAr,
) {
  final ar = account.acName?.trim() ?? '';
  final en = account.acEName?.trim() ?? '';
  if (isAr) return ar.isNotEmpty ? ar : en;
  return en.isNotEmpty ? en : ar;
}

class StatementAccountSwitcher extends StatelessWidget {
  const StatementAccountSwitcher({
    super.key,
    required this.accounts,
    required this.selected,
    required this.onSelected,
  });

  final List<CustomerAccountStatementResponseModel> accounts;

  final int selected;

  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'statement_accounts_count'.tr(args: ['${accounts.length}']),
          style: AppTextTheme.caption.copyWith(color: AppColors.textMuted),
        ),
        SizedBox(height: 6.h),
        SizedBox(
          height: 40.h,
          child: ListView.separated(
            key: const ValueKey('statement_account_switcher'),
            scrollDirection: Axis.horizontal,
            itemCount: accounts.length,
            separatorBuilder: (_, __) => SizedBox(width: 8.w),
            itemBuilder: (context, i) => ChoiceChip(
              key: ValueKey('statement_account_$i'),
              selected: i == selected,
              onSelected: (_) => onSelected(i),
              label: Text(
                statementAccountName(accounts[i], isAr),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        SizedBox(height: 12.h),
      ],
    );
  }
}
