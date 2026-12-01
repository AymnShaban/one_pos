import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../responsive/app_responsive.dart';

abstract final class AppBreakpoints {
  static const double tablet = AppResponsive.mobileBreakpoint;
  static const double large = AppResponsive.tabletBreakpoint;
}

abstract final class AppFontScale {
  static const double designShortestSide = 375;

  static double forShortestSide(double shortest) {
    if (shortest >= AppBreakpoints.large) return 1.25;
    if (shortest >= AppBreakpoints.tablet) return 1.15;
    return (shortest / designShortestSide).clamp(0.92, 1.0);
  }

  static double resolveSp(num fontSize, ScreenUtil instance) =>
      fontSize *
      forShortestSide(math.min(instance.screenWidth, instance.screenHeight));
}

class AppTextScaleScope extends StatelessWidget {
  const AppTextScaleScope({super.key, required this.child});

  static const double minSystemScale = 0.9;
  static const double maxSystemScale = 1.25;

  final Widget child;

  static double effectiveScale(double systemScale) =>
      systemScale.clamp(minSystemScale, maxSystemScale);

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final system = mq.textScaler.scale(14) / 14;
    return MediaQuery(
      data: mq.copyWith(textScaler: TextScaler.linear(effectiveScale(system))),
      child: child,
    );
  }
}
