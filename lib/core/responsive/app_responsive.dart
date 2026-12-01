import 'package:flutter/material.dart';

class AppResponsive {
  AppResponsive._();

  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;

  static const double posSplitMinWidth = 840;

  static double width(BuildContext context) {
    return MediaQuery.sizeOf(context).width;
  }

  static double height(BuildContext context) {
    return MediaQuery.sizeOf(context).height;
  }

  static bool isMobile(BuildContext context) {
    return width(context) < mobileBreakpoint;
  }

  static bool isTablet(BuildContext context) {
    final screenWidth = width(context);

    return screenWidth >= mobileBreakpoint && screenWidth < tabletBreakpoint;
  }

  static bool isDesktop(BuildContext context) {
    return width(context) >= tabletBreakpoint;
  }

  static bool isMobileOrTablet(BuildContext context) {
    return width(context) < tabletBreakpoint;
  }

  static T responsive<T>({
    required BuildContext context,
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    if (isMobile(context)) {
      return mobile;
    }

    if (isTablet(context)) {
      return tablet ?? mobile;
    }

    return desktop ?? tablet ?? mobile;
  }
}
