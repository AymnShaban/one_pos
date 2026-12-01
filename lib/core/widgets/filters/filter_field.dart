import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_colors.dart';
import 'filter_dialog.dart';

export 'filter_dialog.dart';

class FilterField extends StatelessWidget {
  final String label;
  final String? value;
  final String placeholder;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onClear;
  final IconData? icon;
  final bool isCompact;
  final List<String>? options;
  final bool enableSearch;
  final Function(String?)? onChanged;
  final String? searchHint;

  const FilterField({
    super.key,
    required this.label,
    this.value,
    required this.placeholder,
    this.isSelected = false,
    this.onTap,
    this.onClear,
    this.icon,
    this.isCompact = false,
    this.options,
    this.enableSearch = false,
    this.onChanged,
    this.searchHint,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (onTap != null) {
          onTap!();
        } else if (options != null && options!.isNotEmpty) {
          _showSelectionDialog(context);
        }
      },
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 12.w : 16.w,
          vertical: isCompact ? 10.h : 12.h,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: isSelected ? AppColors.line : AppColors.line,
            width: isSelected ? 1 : 1,
          ),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: AppColors.blueBg,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Icon(
                  icon,
                  color: AppColors.blue,
                  size: isCompact ? 14.sp : 16.sp,
                ),
              ),
              SizedBox(width: isCompact ? 8.w : 12.w),
            ],
            Expanded(
              child: Text(
                value ?? placeholder,
                style: TextStyle(
                  fontSize: isCompact ? 12.sp : 14.sp,
                  color: isSelected ? AppColors.textDark : AppColors.textMuted,
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isSelected && onClear != null)
              InkWell(
                onTap: onClear,
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  padding: EdgeInsets.all(4.w),
                  child: Icon(
                    Icons.close,
                    color: AppColors.textMuted,
                    size: isCompact ? 16.sp : 18.sp,
                  ),
                ),
              ),
            if (!isSelected)
              Icon(
                Icons.arrow_drop_down,
                color: AppColors.textMuted,
                size: isCompact ? 20.sp : 24.sp,
              ),
          ],
        ),
      ),
    );
  }

  void _showSelectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => FilterDialog(
        title: label,
        options: options!,
        enableSearch: enableSearch,
        searchHint: searchHint ?? 'Search...',
        onSelected: (selected) {
          if (onChanged != null) {
            onChanged!(selected);
          }
          Navigator.pop(dialogContext);
        },
      ),
    );
  }
}
