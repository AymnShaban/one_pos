import '../../../../../../core/helper/helper.dart';

class BranchCheckboxTile extends StatelessWidget {
  final String displayName;
  final bool isSelected;
  final ValueChanged<bool?> onChanged;

  const BranchCheckboxTile({
    super.key,
    required this.displayName,
    required this.isSelected,
    required this.onChanged,
  });

  static final WidgetStateProperty<Color?> _overlayColor =
      WidgetStateProperty.resolveWith<Color?>(
    (states) => states.contains(WidgetState.selected)
        ? AppColors.blue.withValues(alpha: 0.1)
        : null,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: CheckboxListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
        dense: true,
        visualDensity: VisualDensity.compact,
        title: Text(
          displayName,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? AppColors.blue : AppColors.textDark,
          ),
        ),
        value: isSelected,
        onChanged: onChanged,
        activeColor: AppColors.blue,
        checkColor: AppColors.white,
        controlAffinity: ListTileControlAffinity.leading,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
        tileColor: Colors.transparent,
        selected: isSelected,
        selectedTileColor: Colors.transparent,
        overlayColor: _overlayColor,
      ),
    );
  }
}
