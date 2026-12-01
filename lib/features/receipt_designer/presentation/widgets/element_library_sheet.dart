import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../data/models/receipt_template.dart';
import 'designer_sheet_grip.dart';
import 'element_ui.dart';

class ElementLibrarySheet extends StatelessWidget {
  const ElementLibrarySheet({
    super.key,
    required this.controller,
    required this.onSelected,
  });

  final ScrollController controller;
  final ValueChanged<ReceiptElementType> onSelected;

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<ReceiptElementType> onSelected,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.whiteColor,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (_, controller) =>
            ElementLibrarySheet(controller: controller, onSelected: onSelected),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const types = ReceiptElementType.values;
    return Column(
      children: [
        const DesignerSheetGrip(),
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 8.h),
          child: Row(
            children: [
              Text(
                'receipt_designer.add_element'.tr(),
                style: AppTextTheme.titleSmallBold.copyWith(
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: controller,
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
            itemCount: types.length,
            itemBuilder: (context, i) => _LibraryTile(
              type: types[i],
              onTap: () {
                onSelected(types[i]);
                Navigator.pop(context);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _LibraryTile extends StatelessWidget {
  const _LibraryTile({required this.type, required this.onTap});

  final ReceiptElementType type;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: AppColors.backgroundColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: AppColors.backgroundColor2,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    elIcon(type),
                    size: 20.sp,
                    color: AppColors.mainAppColor,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    elLabel(type),
                    style: AppTextTheme.body2.copyWith(
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                Icon(
                  Icons.add_circle_outline,
                  color: AppColors.mainAppColor,
                  size: 20.sp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
