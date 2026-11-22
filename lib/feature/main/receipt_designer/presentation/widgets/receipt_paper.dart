import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../data/models/receipt_template.dart';

/// Preview stage: a neutral background with the white receipt paper centered.
///
/// The paper width is proportional to the selected roll: 80mm fills the
/// available width at 100% zoom (never upscaled past 1 dot = 1 px), and 58mm
/// is 384/576 of that, so it is visibly narrower. Zoom scales both. When the
/// zoomed paper is wider/taller than the stage it scrolls in both axes.
class ReceiptPreviewStage extends StatelessWidget {
  const ReceiptPreviewStage({
    super.key,
    required this.paper,
    required this.zoom,
    required this.child,
  });

  final ReceiptPaperWidth paper;

  /// Zoom percent (100 = fit).
  final int zoom;

  /// The receipt, laid out at [paper].dots logical pixels wide.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.pageBg,
      child: LayoutBuilder(
        builder: (context, c) {
          final pad = 20.w;
          final available = (c.maxWidth - pad * 2).clamp(80.0, double.infinity);
          // Rolls keep their relative widths (80 mm fills the stage); a sheet
          // (A4) is wider than any roll, so it is fitted on its own width.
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

/// White paper with a soft shadow and a zig-zag torn bottom edge.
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

/// Rectangle whose bottom edge is a zig-zag ("torn receipt").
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
