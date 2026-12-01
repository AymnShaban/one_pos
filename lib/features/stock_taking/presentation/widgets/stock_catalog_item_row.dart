import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/item_model.dart';
import '../../../../core/utils/context_extension.dart';
import '../../../../core/utils/quantity.dart';
import 'stock_metric_cells.dart';

class StockCatalogItemRow extends StatelessWidget {
  final ItemModel item;
  final VoidCallback? onTap;

  const StockCatalogItemRow({super.key, required this.item, this.onTap});

  String _name(bool isAr) {
    final primary = isAr ? item.productArName : item.productEnName;
    if (primary.trim().isNotEmpty) return primary;
    final fallback = isAr ? item.productEnName : item.productArName;
    return fallback.trim().isNotEmpty ? fallback : item.barCode;
  }

  @override
  Widget build(BuildContext context) {
    final code = item.barCode.isNotEmpty ? item.barCode : item.productCode;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: AppColors.borderColor, width: 1.1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _name(context.isArabic),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        code,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                          letterSpacing: .2,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                SizedBox(
                  width: 72.w,
                  child: StockMetricCell(
                    label: 'stock_quantity'.tr(),
                    value: Quantity.format(item.stockQuantity),
                    valueColor: AppColors.textPrimary,
                  ),
                ),
                if (onTap != null) ...[
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.add_circle_outline_rounded,
                    color: AppColors.brand,
                    size: 22.sp,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
