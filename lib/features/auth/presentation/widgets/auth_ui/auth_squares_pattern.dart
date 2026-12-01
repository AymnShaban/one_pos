import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';

class SquaresGrid {
  const SquaresGrid({
    required this.origin,
    this.cell = 44,
    this.gap = 12,
    this.radius = 12,
    this.angle = -0.21,
    this.opacity = 0.07,
  });

  final Offset origin;
  final double cell;
  final double gap;
  final double radius;
  final double angle;
  final double opacity;
}

class AuthSquaresPattern extends StatelessWidget {
  const AuthSquaresPattern({super.key, required this.grids});

  static const List<SquaresGrid> header = [
    SquaresGrid(origin: Offset(0.70, 0.05), opacity: 0.08),
    SquaresGrid(
      origin: Offset(-0.12, 0.58),
      cell: 34,
      gap: 10,
      radius: 10,
      opacity: 0.05,
    ),
  ];

  static const List<SquaresGrid> splash = [
    SquaresGrid(
      origin: Offset(0.55, -0.02),
      cell: 62,
      gap: 16,
      radius: 16,
      opacity: 0.08,
    ),
    SquaresGrid(
      origin: Offset(-0.10, 0.82),
      cell: 40,
      gap: 12,
      radius: 12,
      opacity: 0.05,
    ),
  ];

  final List<SquaresGrid> grids;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(size: Size.infinite, painter: _SquaresPainter(grids)),
    );
  }
}

class _SquaresPainter extends CustomPainter {
  _SquaresPainter(this.grids);

  final List<SquaresGrid> grids;

  @override
  void paint(Canvas canvas, Size size) {
    for (final g in grids) {
      final paint = Paint()
        ..color = AppColors.whiteColor.withValues(alpha: g.opacity);
      final span = g.cell * 3 + g.gap * 2;
      final topLeft = Offset(
        g.origin.dx * size.width,
        g.origin.dy * size.height,
      );
      final center = topLeft + Offset(span / 2, span / 2);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(g.angle);
      for (var r = 0; r < 3; r++) {
        for (var c = 0; c < 3; c++) {
          final rect = Rect.fromLTWH(
            -span / 2 + c * (g.cell + g.gap),
            -span / 2 + r * (g.cell + g.gap),
            g.cell,
            g.cell,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, Radius.circular(g.radius)),
            paint,
          );
        }
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SquaresPainter oldDelegate) => oldDelegate.grids != grids;
}
