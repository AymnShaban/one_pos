import 'package:flutter/material.dart';

import 'product_tile_metrics.dart';

class ProductTileLayout extends StatelessWidget {
  const ProductTileLayout({
    super.key,
    required this.metrics,
    required this.name,
    required this.image,
    required this.unit,
    required this.price,
  });

  final ProductTileMetrics metrics;
  final String name;
  final Widget image;
  final Widget unit;
  final Widget price;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.transparent,
        border: Border.all(color: Colors.grey.shade300, width: 1),
        borderRadius: BorderRadius.circular(metrics.w(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          image,
          const SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: metrics.w(4)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: ProductTileMetrics.nameStyle,
                ),
                const SizedBox(height: 4),
                unit,
                const SizedBox(height: 6),
                price,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
