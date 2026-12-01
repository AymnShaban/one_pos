import '../../utils/helper.dart';

class FilterDropdownField<T> extends StatelessWidget {
  final String? label;
  final T value;
  final List<T> items;
  final String Function(T item) itemText;
  final ValueChanged<T?> onChanged;

  const FilterDropdownField({
    super.key,
    this.label,
    required this.value,
    required this.items,
    required this.itemText,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: EdgeInsets.only(right: 2.w, bottom: 5.h),
            child: Text(
              label!,
              style: TextStyle(fontSize: 11.sp, color: AppColors.textMuted),
            ),
          ),
        Container(
          height: 48.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.line),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              isExpanded: true,
              value: value,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.textMuted,
              ),
              dropdownColor: AppColors.card,
              borderRadius: BorderRadius.circular(12.r),
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
              items: items.map((e) {
                return DropdownMenuItem<T>(
                  value: e,
                  child: Text(
                    itemText(e),
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
