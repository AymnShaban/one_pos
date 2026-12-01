import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/utils/helper.dart';
import 'branch_profit_filter_card.dart';

class BranchProfitChoiceSection extends StatelessWidget {
  final String titleKey;
  final String trueLabelKey;
  final String falseLabelKey;
  final bool value;
  final ValueChanged<bool> onChanged;
  final EdgeInsetsGeometry? padding;

  const BranchProfitChoiceSection({
    super.key,
    required this.titleKey,
    required this.trueLabelKey,
    required this.falseLabelKey,
    required this.value,
    required this.onChanged,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return BranchProfitFilterCard(
      title: titleKey.tr(),
      padding: padding,
      collapsible: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BranchProfitRadioOption(
            label: trueLabelKey.tr(),
            isSelected: value,
            onTap: () => onChanged(true),
          ),
          BranchProfitRadioOption(
            label: falseLabelKey.tr(),
            isSelected: !value,
            onTap: () => onChanged(false),
          ),
        ],
      ),
    );
  }
}

class BranchProfitRadioOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const BranchProfitRadioOption({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const color = AppColors.blue;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 6.h),
        child: Row(
          children: [
            Container(
              width: 16.w,
              height: 16.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? color : AppColors.line,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 8.w,
                        height: 8.h,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                        ),
                      ),
                    )
                  : null,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? color : AppColors.textDark,
                ),
              ),
            ),
            if (isSelected) Icon(Icons.check_circle, color: color, size: 18.sp),
          ],
        ),
      ),
    );
  }
}
