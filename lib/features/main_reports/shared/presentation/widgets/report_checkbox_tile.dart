import 'package:one_pos/core/utils/helper.dart';

class ReportCheckboxTile extends StatelessWidget {
  const ReportCheckboxTile({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.isPartial = false,
    this.emphasized = false,
  });

  final String label;
  final bool isSelected;
  final bool isPartial;
  final bool emphasized;
  final VoidCallback onTap;

  IconData get _icon {
    if (isSelected) return Icons.check_box;
    if (isPartial) return Icons.indeterminate_check_box;
    return Icons.check_box_outline_blank;
  }

  @override
  Widget build(BuildContext context) {
    final active = isSelected || isPartial;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Icon(
              _icon,
              color: active ? AppColors.blue : AppColors.textMuted,
              size: 20.sp,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: isSelected ? AppColors.blue : AppColors.textDark,
                  fontWeight: isSelected || emphasized
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
