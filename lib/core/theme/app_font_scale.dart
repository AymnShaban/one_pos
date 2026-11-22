import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../responsive/app_responsive.dart';

/// Device-class breakpoints for text, reusing the project's existing
/// [AppResponsive] values (600 / 1024). Applied to the screen's SHORTEST side
/// so a phone in landscape is still treated as a phone.
abstract final class AppBreakpoints {
  static const double tablet = AppResponsive.mobileBreakpoint;
  static const double large = AppResponsive.tabletBreakpoint;
}

/// The single source of truth for how big text is across devices.
///
/// ScreenUtil's default `.sp` scales text linearly with the screen
/// (`min(w/375, h/812)`), which made text ~10% too big on common 411dp phones
/// and ~60% bigger on tablets. Every `.sp` in the app (AppTextTheme and ~450
/// direct uses) now goes through [resolveSp] instead:
///
/// * phone (< 600dp): design size, gently reduced on very small phones
///   (`shortest/375`, clamped to 0.92–1.0) — never enlarged;
/// * tablet (600–1024dp): × 1.15;
/// * large (≥ 1024dp): × 1.25.
abstract final class AppFontScale {
  static const double designShortestSide = 375;

  static double forShortestSide(double shortest) {
    if (shortest >= AppBreakpoints.large) return 1.25;
    if (shortest >= AppBreakpoints.tablet) return 1.15;
    return (shortest / designShortestSide).clamp(0.92, 1.0);
  }

  /// `ScreenUtilInit.fontSizeResolver`.
  static double resolveSp(num fontSize, ScreenUtil instance) =>
      fontSize *
      forShortestSide(math.min(instance.screenWidth, instance.screenHeight));
}

/// Clamps the system text scale (accessibility font size) to a range the
/// layouts can take. User changes of the system font size inside the range
/// are still respected. Font size otherwise comes only from [AppFontScale]
/// (device class), there is no in-app text-size preference.
class AppTextScaleScope extends StatelessWidget {
  const AppTextScaleScope({super.key, required this.child});

  /// The system scale is clamped to this range.
  static const double minSystemScale = 0.9;
  static const double maxSystemScale = 1.25;

  final Widget child;

  /// Effective linear scale for a given system scale.
  static double effectiveScale(double systemScale) =>
      systemScale.clamp(minSystemScale, maxSystemScale);

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    // Linear equivalent of the (possibly non-linear) system scaler at 14px.
    final system = mq.textScaler.scale(14) / 14;
    return MediaQuery(
      data: mq.copyWith(textScaler: TextScaler.linear(effectiveScale(system))),
      child: child,
    );
  }
}
