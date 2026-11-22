import '../../../../../../core/helper/helper.dart';

class BranchProfitStatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color bg;
  final Color valueColor;

  const BranchProfitStatPill({
    super.key,
    required this.label,
    required this.value,
    required this.bg,
    this.valueColor = AppColors.ink,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w800,
                color: valueColor,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(fontSize: 10.sp, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
