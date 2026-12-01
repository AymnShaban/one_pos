import 'package:easy_localization/easy_localization.dart';
import '../../utils/helper.dart';

class FilterFieldTile extends StatelessWidget {
  final String? label;
  final String value;
  final String? placeholder;
  final IconData trailingIcon;
  final VoidCallback? onTap;

  const FilterFieldTile({
    super.key,
    this.label,
    required this.value,
    this.placeholder,
    this.trailingIcon = Icons.search,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value.isNotEmpty;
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
        InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 11.h),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  hasValue
                      ? value
                      : (placeholder ?? 'filters.select_placeholder'.tr()),
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: hasValue ? FontWeight.w600 : FontWeight.normal,
                    color: hasValue ? AppColors.textDark : AppColors.textMuted,
                  ),
                ),
                Icon(trailingIcon, size: 16.sp, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
