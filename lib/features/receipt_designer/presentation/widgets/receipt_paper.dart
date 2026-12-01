import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/receipt_template.dart';

class ReceiptPreviewStage extends StatelessWidget {
  const ReceiptPreviewStage({
    super.key,
    required this.paper,
    required this.zoom,
    required this.child,
  });

  final ReceiptPaperWidth paper;

  final int zoom;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.pageBg,
      child: LayoutBuilder(
        builder: (context, c) {
          final pad = 20.w;
          final available = (c.maxWidth - pad * 2).clamp(80.0, double.infinity);
          final fullDots = math
              .max(ReceiptPaperWidth.mm80.dots, paper.dots)
              .toDouble();
          final fit = (available / fullDots).clamp(0.0, 1.0);
          final scale = fit * zoom / 100;
          final displayW = paper.dots * scale;
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: pad),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: available),
                child: Center(
                  child: ReceiptPaper(
                    key: const ValueKey('receipt_paper'),
                    width: displayW,
                    child: SizedBox(
                      width: displayW,
                      child: FittedBox(
                        fit: BoxFit.fitWidth,
                        alignment: Alignment.topCenter,
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class ReceiptPaper extends StatelessWidget {
  const ReceiptPaper({super.key, required this.width, required this.child});

  final double width;
  final Widget child;

  static const double toothHeight = 7;

  @override
  Widget build(BuildContext context) {
    return PhysicalShape(
      clipper: const TornEdgeClipper(toothHeight: toothHeight),
      color: AppColors.whiteColor,
      elevation: 2,
      shadowColor: AppColors.textDark.withValues(alpha: 0.25),
      child: Padding(
        padding: const EdgeInsets.only(bottom: toothHeight + 4),
        child: SizedBox(width: width, child: child),
      ),
    );
  }
}

class TornEdgeClipper extends CustomClipper<Path> {
  const TornEdgeClipper({this.toothHeight = 7, this.toothWidth = 12});

  final double toothHeight;
  final double toothWidth;

  @override
  Path getClip(Size size) {
    final path = Path()..moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height - toothHeight);
    final teeth = (size.width / toothWidth).ceil().clamp(1, 10000);
    final w = size.width / teeth;
    for (var i = teeth; i > 0; i--) {
      final x = i * w;
      path.lineTo(x - w / 2, size.height);
      path.lineTo(x - w, size.height - toothHeight);
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(TornEdgeClipper old) =>
      old.toothHeight != toothHeight || old.toothWidth != toothWidth;
}
