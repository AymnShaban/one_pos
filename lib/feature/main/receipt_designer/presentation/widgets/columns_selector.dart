import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';

/// Width presets offered per column count (label → flex list).
const Map<int, List<MapEntry<String, List<int>>>> receiptWidthPresets = {
  2: [
    MapEntry('50 / 50', [1, 1]),
    MapEntry('60 / 40', [3, 2]),
    MapEntry('70 / 30', [7, 3]),
    MapEntry('40 / 60', [2, 3]),
    MapEntry('30 / 70', [3, 7]),
  ],
  3: [
    MapEntry('33 / 33 / 34', [1, 1, 1]),
    MapEntry('50 / 25 / 25', [2, 1, 1]),
  ],
  4: [
    MapEntry('25 × 4', [1, 1, 1, 1]),
  ],
};

/// "Columns" label + four equal pills (1–4) shown inside the selected row
/// card, plus the width-preset button once the row has 2+ columns.
class ColumnsSelector extends StatelessWidget {
  const ColumnsSelector({
    super.key,
    required this.count,
    required this.onCount,
    required this.onFlex,
  });

  final int count;
  final ValueChanged<int> onCount;
  final ValueChanged<List<int>> onFlex;

  @override
  Widget build(BuildContext context) {
    final presets = receiptWidthPresets[count] ?? const [];
    return Row(
      children: [
        Text(
          'receipt_designer.columns'.tr(),
          style: AppTextTheme.caption.copyWith(color: AppColors.textMuted),
        ),
        SizedBox(width: 10.w),
        for (var n = 1; n <= 4; n++) ...[
          if (n > 1) SizedBox(width: 6.w),
          Expanded(child: _pill(n)),
        ],
        if (presets.isNotEmpty) ...[
          SizedBox(width: 6.w),
          PopupMenuButton<List<int>>(
            key: const ValueKey('columns_width_button'),
            tooltip: 'receipt_designer.width'.tr(),
            onSelected: onFlex,
            itemBuilder: (_) => [
              for (final p in presets)
                PopupMenuItem<List<int>>(value: p.value, child: Text(p.key)),
            ],
            child: Container(
              height: 34.h,
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: AppColors.line),
              ),
              child: Icon(
                Icons.view_week_outlined,
                size: 18.sp,
                color: AppColors.mainAppColor,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _pill(int n) {
    final selected = n == count;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        key: ValueKey('columns_pill_$n'),
        onTap: () => onCount(n),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 34.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.mainAppColor : AppColors.line,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Text(
            '$n',
            style: AppTextTheme.body2Bold.copyWith(
              color: selected ? AppColors.whiteColor : AppColors.textDark,
            ),
          ),
        ),
      ),
    );
  }
}
