import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/item_model.dart';
import 'product_tile_metrics.dart';

class ProductUnitSelector extends StatelessWidget {
  const ProductUnitSelector({
    super.key,
    required this.product,
    required this.selected,
    required this.isArabic,
    required this.metrics,
    required this.onChanged,
  });

  final ItemModel product;
  final ProductUnit? selected;
  final bool isArabic;
  final ProductTileMetrics metrics;
  final ValueChanged<ProductUnit?> onChanged;

  @override
  Widget build(BuildContext context) {
    final units = product.units;

    if (units.length <= 1) {
      final name = isArabic
          ? (product.unitArName ?? product.defaultUnitArName ?? '')
          : (product.unitEnName ?? product.defaultUnitEnName ?? '');
      final unitString = name.trim();

      if (unitString.isEmpty) return const SizedBox.shrink();
      return Text(
        unitString,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: ProductTileMetrics.unitStyle,
      );
    }

    return Container(
      height: metrics.h(ProductTileMetrics.unitPickerHeight),
      padding: EdgeInsets.symmetric(horizontal: metrics.w(8)),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F8),
        borderRadius: BorderRadius.circular(metrics.w(8)),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ProductUnit>(
          value: selected ?? units.first,
          isDense: true,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down,
            size: 16.sp,
            color: Colors.grey.shade700,
          ),
          style: TextStyle(
            color: Colors.grey.shade800,
            fontSize: 11.sp,
            fontWeight: FontWeight.w500,
          ),
          items: units
              .map(
                (u) => DropdownMenuItem<ProductUnit>(
                  value: u,
                  child: Text(
                    isArabic ? u.unitArName : u.unitEnName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
