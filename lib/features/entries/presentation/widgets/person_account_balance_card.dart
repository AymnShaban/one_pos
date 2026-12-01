import 'package:easy_localization/easy_localization.dart';

import '../../entries_imports.dart';

class PersonAccountBalanceCard extends StatelessWidget {
  const PersonAccountBalanceCard({
    super.key,
    required this.isLoading,
    required this.account,
    required this.balance,
    required this.isCredit,
  });

  final bool isLoading;
  final AccountModel? account;
  final AccountBalanceModel? balance;
  final bool isCredit;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.line),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    final currentBalance = balance;
    final currentAccount = account;
    if (currentBalance == null || currentAccount == null) {
      return const SizedBox.shrink();
    }

    final value = isCredit ? currentBalance.credit : currentBalance.debit;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.05),
            blurRadius: 4.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AccountHeader(
            title:
                '${currentAccount.acName ?? ''} (${currentAccount.acCode ?? ''})',
          ),
          SizedBox(height: 12.h),
          const Divider(color: AppColors.line),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'balance'.tr(),
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                currentBalance.balance.toStringAsFixed(3),
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: currentBalance.balance < 0
                      ? Colors.red
                      : AppColors.brandDark,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: _BalanceTile(
                  label: 'debit'.tr(),
                  value: currentBalance.debit,
                  color: Colors.red,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _BalanceTile(
                  label: 'credit'.tr(),
                  value: currentBalance.credit,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          const Divider(color: AppColors.line),
          _VoucherValueRow(value: value, isCredit: isCredit),
        ],
      ),
    );
  }
}

class _AccountHeader extends StatelessWidget {
  const _AccountHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(6.w),
          decoration: BoxDecoration(
            color: AppColors.brand.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            Icons.account_balance,
            size: 16.sp,
            color: AppColors.brand,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }
}

class _BalanceTile extends StatelessWidget {
  const _BalanceTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value.toStringAsFixed(3),
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _VoucherValueRow extends StatelessWidget {
  const _VoucherValueRow({required this.value, required this.isCredit});

  final double value;
  final bool isCredit;

  @override
  Widget build(BuildContext context) {
    final color = isCredit ? Colors.green : Colors.red;
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.brand.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${'voucher_value'.tr()}: ',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          Text(
            value.toStringAsFixed(3),
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.brand,
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: Text(
              isCredit ? 'credit'.tr() : 'debit'.tr(),
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
