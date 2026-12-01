import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../data/models/receipt_template.dart';

class PropsCard extends StatelessWidget {
  const PropsCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: child,
    );
  }
}

class PropsLabel extends StatelessWidget {
  const PropsLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        text,
        style: AppTextTheme.caption.copyWith(
          color: AppColors.grey,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class PropsSwitchRow extends StatelessWidget {
  const PropsSwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onToggle,
  });

  final String label;
  final bool value;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.start,
            style: AppTextTheme.body2.copyWith(color: AppColors.textDark),
          ),
        ),
        Switch(
          value: value,
          onChanged: (_) => onToggle(),
          activeThumbColor: Colors.white,
          activeTrackColor: AppColors.mainAppColor,
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: AppColors.grey.withValues(alpha: 0.35),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ],
    );
  }
}

class ElementAlignSelector extends StatelessWidget {
  const ElementAlignSelector({
    super.key,
    required this.align,
    required this.isAr,
    required this.onChanged,
  });

  final ReceiptAlign align;
  final bool isAr;
  final ValueChanged<ReceiptAlign> onChanged;

  static const _options = ['start', 'center', 'end'];

  ReceiptAlign _toAlign(String logical) {
    switch (logical) {
      case 'start':
        return isAr ? ReceiptAlign.right : ReceiptAlign.left;
      case 'end':
        return isAr ? ReceiptAlign.left : ReceiptAlign.right;
      default:
        return ReceiptAlign.center;
    }
  }

  String get _current {
    if (align == ReceiptAlign.center) return 'center';
    final startAbs = isAr ? ReceiptAlign.right : ReceiptAlign.left;
    return align == startAbs ? 'start' : 'end';
  }

  @override
  Widget build(BuildContext context) {
    final sel = _current;
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: _options.map((o) {
          final isSel = o == sel;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(_toAlign(o)),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: EdgeInsets.symmetric(vertical: 10.h),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSel ? AppColors.mainAppColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(9.r),
                ),
                child: Text(
                  'receipt_designer.align_$o'.tr(),
                  style: AppTextTheme.captionBold.copyWith(
                    color: isSel ? Colors.white : AppColors.textDark,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
