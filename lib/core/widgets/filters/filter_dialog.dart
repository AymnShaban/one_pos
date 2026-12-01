import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_colors.dart';

class FilterDialog extends StatefulWidget {
  final String title;
  final List<String> options;
  final bool enableSearch;
  final String searchHint;
  final Function(String) onSelected;

  const FilterDialog({
    super.key,
    required this.title,
    required this.options,
    this.enableSearch = false,
    this.searchHint = 'Search...',
    required this.onSelected,
  });

  @override
  State<FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  String searchQuery = '';

  List<String> get filteredOptions {
    if (searchQuery.isEmpty) return widget.options;
    return widget.options
        .where(
          (option) => option.toLowerCase().contains(searchQuery.toLowerCase()),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final options = filteredOptions;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      titlePadding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 12.h),
      contentPadding: EdgeInsets.zero,
      title: Text(
        widget.title,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.textDark,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: 400.h,
        child: Column(
          children: [
            if (widget.enableSearch) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Container(
                  height: 44.h,
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundColor,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: AppColors.mainAppColor),
                  ),
                  child: TextField(
                    autofocus: true,
                    onChanged: (value) => setState(() => searchQuery = value),
                    style: TextStyle(fontSize: 14.sp),
                    decoration: InputDecoration(
                      hintText: widget.searchHint,
                      hintStyle: const TextStyle(color: AppColors.textMuted),
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppColors.textMuted,
                        size: 20.sp,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
            ],
            Expanded(
              child: options.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 48.sp,
                            color: AppColors.textMuted,
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            'no_results_found'.tr(),
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      itemCount: options.length,
                      separatorBuilder: (context, index) =>
                          Divider(height: 1.h, color: AppColors.line),
                      itemBuilder: (context, index) {
                        final option = options[index];
                        return Material(
                          color: Colors.transparent,
                          child: ListTile(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 4.h,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: AppColors.backgroundColor,
                              radius: 16.r,
                              child: Text(
                                option.isNotEmpty
                                    ? option[0].toUpperCase()
                                    : '?',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              option,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.normal,
                                color: AppColors.textDark,
                              ),
                            ),
                            onTap: () => widget.onSelected(option),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'cancel'.tr(),
            style: TextStyle(fontSize: 14.sp, color: AppColors.textMuted),
          ),
        ),
      ],
      actionsPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
    );
  }
}
