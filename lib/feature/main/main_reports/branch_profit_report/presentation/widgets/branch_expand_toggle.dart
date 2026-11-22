import '../../../../../../core/helper/helper.dart';

class BranchExpandToggle extends StatelessWidget {
  final bool isExpanded;
  final VoidCallback onTap;

  const BranchExpandToggle({
    super.key,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.all(6.w),
        decoration: BoxDecoration(
          color: AppColors.line.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Icon(
          isExpanded ? Icons.expand_less : Icons.expand_more,
          color: AppColors.textMuted,
          size: 20.sp,
        ),
      ),
    );
  }
}
