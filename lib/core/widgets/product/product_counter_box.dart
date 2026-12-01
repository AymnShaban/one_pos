import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_colors.dart';
import 'product_tile_metrics.dart';

class ProductCounterBox extends StatelessWidget {
  const ProductCounterBox({
    super.key,
    required this.metrics,
    required this.quantity,
    required this.canAdd,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
  });

  static const Color _accent = Color(0xFFD94A38);

  final ProductTileMetrics metrics;
  final int quantity;
  final bool canAdd;
  final VoidCallback onAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final m = metrics;
    if (quantity == 0 && canAdd) {
      return InkWell(
        onTap: onAdd,
        borderRadius: BorderRadius.circular(m.w(20)),
        child: Container(
          width: m.w(36),
          height: m.w(36),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.grey.shade300, width: 1),
          ),
          child: Center(
            child: Icon(Icons.add, color: _accent, size: 20.sp),
          ),
        ),
      );
    }

    return IntrinsicWidth(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: m.w(36),
        padding: EdgeInsets.symmetric(horizontal: m.w(4)),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(m.w(18)),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _CounterButton(
              metrics: m,
              icon: Icons.remove,
              color: Colors.black87,
              onTap: onDecrement,
            ),
            Container(
              constraints: BoxConstraints(minWidth: m.w(32)),
              padding: EdgeInsets.symmetric(horizontal: m.w(4)),
              child: Text(
                '$quantity',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            if (canAdd)
              _CounterButton(
                metrics: m,
                icon: Icons.add,
                color: _accent,
                onTap: onIncrement,
              ),
          ],
        ),
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  const _CounterButton({
    required this.metrics,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final ProductTileMetrics metrics;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(metrics.w(14)),
      onTap: onTap,
      child: Container(
        width: metrics.w(28),
        height: metrics.h(28),
        decoration: const BoxDecoration(
          color: Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Icon(icon, color: color, size: 18.sp),
        ),
      ),
    );
  }
}
