import '../../../../../../core/helper/helper.dart';

class BranchProfitMiniChip extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;
  final Color bg;

  const BranchProfitMiniChip({
    super.key,
    required this.value,
    required this.label,
    this.valueColor = AppColors.ink,
    this.bg = const Color(0xFFF7F9FC),
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(9.r),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w800,
                color: valueColor,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(fontSize: 10.sp, color: AppColors.muted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
