import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../flexible_image.dart';
import 'product_tile_metrics.dart';

class ProductTileImage extends StatelessWidget {
  const ProductTileImage({
    super.key,
    required this.metrics,
    required this.imageSource,
    required this.isOutOfStock,
    this.counter,
  });

  final ProductTileMetrics metrics;
  final String imageSource;
  final bool isOutOfStock;
  final Widget? counter;

  @override
  Widget build(BuildContext context) {
    final m = metrics;
    final counter = this.counter;
    return Container(
      height: m.h(ProductTileMetrics.imageHeight),
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(m.w(16)),
      ),
      child: Stack(
        children: [
          Center(
            child: Padding(
              padding: EdgeInsets.all(m.w(12)),
              child: FlexibleImage(
                source: imageSource,
                height: m.h(100),
                width: m.w(100),
                fit: BoxFit.contain,
                isProduct: true,
              ),
            ),
          ),
          if (isOutOfStock) _OutOfStockBanner(metrics: m),
          if (counter != null)
            Positioned(bottom: m.h(8), right: m.w(8), child: counter),
        ],
      ),
    );
  }
}

class _OutOfStockBanner extends StatelessWidget {
  const _OutOfStockBanner({required this.metrics});

  final ProductTileMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final m = metrics;
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(m.w(16)),
        ),
        child: Center(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: m.w(8), vertical: m.h(4)),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(m.w(4)),
            ),
            child: Text(
              'unavailable'.tr(),
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
