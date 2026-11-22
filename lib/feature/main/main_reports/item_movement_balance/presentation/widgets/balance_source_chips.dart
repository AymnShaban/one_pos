import '../../item_movement_balance_import.dart';

class BalanceSourceChips extends StatelessWidget {
  const BalanceSourceChips({
    super.key,
    required this.names,
    required this.selectedNames,
    required this.placeholder,
    required this.onToggle,
  });

  final List<String> names;
  final Set<String> selectedNames;
  final String placeholder;
  final void Function(String name, bool isSelected) onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 10.h),
        if (names.isNotEmpty)
          Wrap(
            spacing: 4.w,
            runSpacing: 4.h,
            children: [
              for (final name in names)
                _SourceChip(
                  name: name,
                  isSelected: selectedNames.contains(name),
                  onToggle: onToggle,
                ),
            ],
          )
        else
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Text(
              placeholder,
              style: TextStyle(fontSize: 12.sp, color: AppColors.textMuted),
            ),
          ),
      ],
    );
  }
}

class _SourceChip extends StatelessWidget {
  const _SourceChip({
    required this.name,
    required this.isSelected,
    required this.onToggle,
  });

  final String name;
  final bool isSelected;
  final void Function(String name, bool isSelected) onToggle;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(
        name,
        style: TextStyle(
          fontSize: 12.sp,
          color: isSelected ? AppColors.white : AppColors.textDark,
        ),
      ),
      selected: isSelected,
      onSelected: (_) => onToggle(name, isSelected),
      backgroundColor: AppColors.white,
      selectedColor: AppColors.blue,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6.r),
        side: BorderSide(color: isSelected ? AppColors.blue : AppColors.line),
      ),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
    );
  }
}
