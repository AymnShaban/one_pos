import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/app_colors.dart';
import 'app_typography.dart';

abstract interface class AppTextTheme {
  static final TextStyle _baseStyle = TextStyle(
    fontFamily: AppTypography.fontFamily,
    height: AppLineHeights.body,
    color: AppColors.black,
  );

  static TextStyle _s(
    double size, [
    FontWeight weight = AppFontWeights.regular,
    double height = AppLineHeights.body,
  ]) => _baseStyle.copyWith(
    fontSize: size.sp,
    fontWeight: weight,
    height: height,
  );

  static const FontWeight _b = AppFontWeights.bold;
  static const double _h = AppLineHeights.heading;
  static const double _l = AppLineHeights.label;

  static TextStyle get heading1 => _s(AppFontSizes.stat, _b, _h);
  static TextStyle get heading2 => _s(AppFontSizes.title, _b, _h);

  static TextStyle get body1 => _s(AppFontSizes.subtitle);
  static TextStyle get body1Bold => _s(AppFontSizes.subtitle, _b, _h);

  static TextStyle get body2 => _s(AppFontSizes.body);
  static TextStyle get body2Bold => _s(AppFontSizes.body, _b);

  static TextStyle get caption =>
      _s(AppFontSizes.caption, AppFontWeights.regular, _l);
  static TextStyle get captionBold => _s(AppFontSizes.caption, _b, _l);

  static TextStyle get bodyLarge => _s(30, AppFontWeights.regular, _h);
  static TextStyle get bodyMedium =>
      _s(AppFontSizes.stat, AppFontWeights.regular, _h);
  static TextStyle get bodySmall => _s(AppFontSizes.body);

  static TextStyle get labelLarge =>
      _s(AppFontSizes.body, AppFontWeights.medium, _l);
  static TextStyle get labelMedium =>
      _s(AppFontSizes.caption, AppFontWeights.medium, _l);
  static TextStyle get labelSmall6 => _s(6, AppFontWeights.regular, _l);
  static TextStyle get labelSmall8 => _s(8, AppFontWeights.regular, _l);
  static TextStyle get labelSmall9 => _s(9, AppFontWeights.regular, _l);
  static TextStyle get labelSmall9Bold => _s(9, _b, _l);
  static TextStyle get labelMedium11 =>
      _s(AppFontSizes.small, AppFontWeights.regular, _l);
  static TextStyle get labelMedium11Bold => _s(AppFontSizes.small, _b, _l);
  static TextStyle get labelSmall =>
      _s(AppFontSizes.micro, AppFontWeights.regular, _l);

  static TextStyle get titleLarge => _s(22, AppFontWeights.regular, _h);
  static TextStyle get titleLargeBold => _s(22, _b, _h);
  static TextStyle get titleMedium =>
      _s(AppFontSizes.headline, AppFontWeights.regular, _h);
  static TextStyle get titleSmall =>
      _s(AppFontSizes.title, AppFontWeights.regular, _h);
  static TextStyle get titleSmallBold => _s(AppFontSizes.title, _b, _h);

  static TextStyle get displayLarge => _s(34, AppFontWeights.regular, _h);
  static TextStyle get displayMedium =>
      _s(AppFontSizes.display, AppFontWeights.regular, _h);
  static TextStyle get displaySmall => _s(22, AppFontWeights.regular, _h);

  static TextStyle get headlineLarge => _s(34, _b, _h);
  static TextStyle get headlineMedium =>
      _s(AppFontSizes.display, AppFontWeights.regular, _h);
  static TextStyle get headlineSmall =>
      _s(AppFontSizes.stat, AppFontWeights.regular, _h);

  static TextTheme get materialTextTheme => TextTheme(
    displayLarge: _s(AppFontSizes.display, _b, _h),
    displayMedium: _s(AppFontSizes.stat, _b, _h),
    displaySmall: _s(22, _b, _h),
    headlineLarge: _s(22, _b, _h),
    headlineMedium: _s(AppFontSizes.headline, _b, _h),
    headlineSmall: _s(AppFontSizes.title, _b, _h),
    titleLarge: _s(AppFontSizes.title, _b, _h),
    titleMedium: _s(AppFontSizes.subtitle, AppFontWeights.semiBold, _h),
    titleSmall: _s(AppFontSizes.body, AppFontWeights.semiBold),
    bodyLarge: _s(AppFontSizes.subtitle),
    bodyMedium: _s(AppFontSizes.body),
    bodySmall: _s(AppFontSizes.caption, AppFontWeights.regular, _l),
    labelLarge: _s(AppFontSizes.body, AppFontWeights.semiBold, _l),
    labelMedium: _s(AppFontSizes.caption, AppFontWeights.medium, _l),
    labelSmall: _s(AppFontSizes.small, AppFontWeights.medium, _l),
  );
}
