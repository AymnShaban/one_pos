import '../../../../../../core/helper/helper.dart';

class BranchProfitAccentIcon extends StatelessWidget {
  const BranchProfitAccentIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34.w,
      height: 34.h,
      decoration: BoxDecoration(
        color: AppColors.blue,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Icon(
        Icons.account_balance_wallet,
        color: AppColors.white,
        size: 16.sp,
      ),
    );
  }
}
