import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../data/models/receipt_template.dart';

/// "Spacing between elements" receipt setting: Compact / Normal / Relaxed
/// presets plus a fine-tune slider ([ReceiptSpacing.min]..[ReceiptSpacing.max]).
/// Drives `ReceiptTemplate.elementSpacing`, which the shared renderer applies
/// to the preview and the printed receipt alike. RTL-safe (directional
/// paddings, the slider mirrors with the ambient Directionality).
class ReceiptSpacingControl extends StatelessWidget {
  const ReceiptSpacingControl({
    super.key,
    required this.units,
    required this.onChanged,
  });

  final int units;
  final ValueChanged<int> onChanged;

  static String _presetKey(ReceiptSpacingPreset p) => switch (p) {
    ReceiptSpacingPreset.compact => 'receipt_designer.spacing_compact',
    ReceiptSpacingPreset.normal => 'receipt_designer.spacing_normal',
    ReceiptSpacingPreset.relaxed => 'receipt_designer.spacing_relaxed',
  };

  @override
  Widget build(BuildContext context) {
    final selected = ReceiptSpacingPreset.of(units);
    return Container(
      key: const ValueKey('receipt_spacing_control'),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 8.h, 12.w, 4.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                Icons.format_line_spacing,
                size: 18.sp,
                color: AppColors.mainAppColor,
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  'receipt_designer.element_spacing'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.captionBold.copyWith(
                    color: AppColors.textDark,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final p in ReceiptSpacingPreset.values)
                        Padding(
                          padding: EdgeInsetsDirectional.only(start: 4.w),
                          child: _pill(
                            key: ValueKey('spacing_${p.name}'),
                            label: _presetKey(p).tr(),
                            selected: p == selected,
                            onTap: () => onChanged(p.units),
                          ),
                        ),
                    ],
                  ),
                ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 14,
                    ),
                  ),
                  child: Slider(
                    key: const ValueKey('spacing_slider'),
                    value: ReceiptSpacing.clamp(units).toDouble(),
                    min: ReceiptSpacing.min.toDouble(),
                    max: ReceiptSpacing.max.toDouble(),
                    divisions: ReceiptSpacing.max - ReceiptSpacing.min,
                    activeColor: AppColors.mainAppColor,
                    inactiveColor: AppColors.line,
                    label: '$units',
                    onChanged: (v) => onChanged(v.round()),
                  ),
                ),
              ),
              SizedBox(
                width: 28.w,
                child: Text(
                  '$units',
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: AppTextTheme.captionBold.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pill({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.mainAppColor : AppColors.lightGray,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: selected ? AppColors.mainAppColor : AppColors.line,
          ),
        ),
        child: Text(
          label,
          style: (selected ? AppTextTheme.captionBold : AppTextTheme.caption)
              .copyWith(
                color: selected ? AppColors.whiteColor : AppColors.textDark,
              ),
        ),
      ),
    );
  }
}
