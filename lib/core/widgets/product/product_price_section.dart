import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_colors.dart';
import '../../permissions/permissions.dart';
import '../../theme/app_text_theme.dart';
import 'product_tile_metrics.dart';

class ProductPriceSection extends StatelessWidget {
  final double price;
  final double priceAfterDiscount;
  final bool hasDiscount;
  final double? customerQuantity;

  final String? currencyLabel;

  const ProductPriceSection({
    super.key,
    required this.price,
    required this.priceAfterDiscount,
    required this.hasDiscount,
    this.customerQuantity,
    this.currencyLabel,
  });

  static Widget _fit(Widget child) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final currency = (currencyLabel != null && currencyLabel!.isNotEmpty)
        ? currencyLabel!
        : 'EGP'.tr();
    final hasLimit = customerQuantity != null && customerQuantity! > 0;

    return PriceGuard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: _fit(
                  Text(
                    '${priceAfterDiscount.toStringAsFixed(3)} $currency',
                    maxLines: 1,
                    style: ProductTileMetrics.priceStyle,
                  ),
                ),
              ),
              if (hasDiscount && !hasLimit) ...[
                const SizedBox(width: 4),
                Flexible(
                  child: _fit(
                    Text(
                      '${price.toStringAsFixed(3)} $currency',
                      maxLines: 1,
                      semanticsLabel:
                          '${'instead_of'.tr()} ${price.toStringAsFixed(3)} $currency',
                      style: ProductTileMetrics.oldPriceStyle,
                    ),
                  ),
                ),
              ],
              if (hasLimit && hasDiscount) ...[
                const SizedBox(width: 4),
                Flexible(
                  child: _fit(
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.w,
                        vertical: 1.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mainAppColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        '${'limit'.tr()} ${customerQuantity!.toInt()}',
                        maxLines: 1,
                        style: AppTextTheme.labelSmall9Bold.copyWith(
                          color: AppColors.mainAppColor,
                          fontSize: 9.sp,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (hasLimit && hasDiscount)
            Padding(
              padding: EdgeInsets.only(top: 2.h),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${'after_limit_price'.tr()}: ',
                      style: AppTextTheme.labelSmall9Bold.copyWith(
                        fontSize: 9.sp,
                      ),
                    ),
                    TextSpan(
                      text: '${price.toStringAsFixed(3)} $currency',
                      style: AppTextTheme.captionBold.copyWith(
                        color: Colors.grey,
                        fontSize: 9.sp,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }
}
