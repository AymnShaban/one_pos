import 'package:easy_localization/easy_localization.dart';

import '../../revenue_analysis_import.dart';

class RevenuePeriodTypeChips extends StatelessWidget {
  final PeriodType selectedType;
  final ValueChanged<PeriodType> onChanged;

  const RevenuePeriodTypeChips({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Wrap(
        spacing: 8.w,
        children: PeriodType.values
            .map(
              (type) => _PeriodTypeChip(
                type: type,
                isSelected: selectedType == type,
                onSelected: onChanged,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _PeriodTypeChip extends StatelessWidget {
  final PeriodType type;
  final bool isSelected;
  final ValueChanged<PeriodType> onSelected;

  const _PeriodTypeChip({
    required this.type,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        type.name.tr(),
        style: TextStyle(
          fontSize: 13.sp,
          color: isSelected ? AppColors.white : AppColors.textDark,
        ),
      ),
      selected: isSelected,
      onSelected: (_) => onSelected(type),
      selectedColor: AppColors.blue,
      backgroundColor: AppColors.backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.r),
        side: BorderSide(color: isSelected ? AppColors.blue : AppColors.line),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
    );
  }
}
