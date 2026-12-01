import 'package:flutter/material.dart';

class ReceiptDashedLine extends StatelessWidget {
  final Color color;
  final double thickness;
  final double dash;
  final double gap;

  const ReceiptDashedLine({
    super.key,
    required this.color,
    this.thickness = 1,
    this.dash = 4,
    this.gap = 3,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: thickness,
      width: double.infinity,
      child: CustomPaint(painter: _DashPainter(color, thickness, dash, gap)),
    );
  }
}

class _DashPainter extends CustomPainter {
  final Color color;
  final double thickness;
  final double dash;
  final double gap;

  _DashPainter(this.color, this.thickness, this.dash, this.gap);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (double x = 0; x < size.width; x += dash + gap) {
      final w = (x + dash > size.width) ? size.width - x : dash;
      canvas.drawRect(Rect.fromLTWH(x, 0, w, thickness), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) =>
      old.color != color ||
      old.thickness != thickness ||
      old.dash != dash ||
      old.gap != gap;
}
