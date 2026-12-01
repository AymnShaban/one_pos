import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/app_colors.dart';

abstract final class AppFontWeights {
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
}

abstract final class AppFontSizes {
  static const double micro = 10;
  static const double small = 11;
  static const double caption = 12;
  static const double description = 13;
  static const double body = 14;
  static const double subtitle = 16;
  static const double title = 18;
  static const double headline = 20;
  static const double stat = 24;
  static const double display = 28;
}

abstract final class AppLineHeights {
  static const double heading = 1.35;
  static const double label = 1.4;
  static const double body = 1.5;
}

abstract final class AppTypography {
  static const String fontFamily = 'Cairo';

  static TextStyle _style(
    double size,
    FontWeight weight, {
    double height = AppLineHeights.body,
    Color color = AppColors.textDark,
  }) => TextStyle(
    fontFamily: fontFamily,
    fontSize: size.sp,
    fontWeight: weight,
    height: height,
    color: color,
  );

  static TextStyle get screenTitle => _style(
    AppFontSizes.headline,
    AppFontWeights.bold,
    height: AppLineHeights.heading,
  );

  static TextStyle get appBarTitle => _style(
    AppFontSizes.title,
    AppFontWeights.bold,
    height: AppLineHeights.heading,
  );

  static TextStyle get sectionTitle => _style(
    AppFontSizes.subtitle,
    AppFontWeights.bold,
    height: AppLineHeights.heading,
  );

  static TextStyle get cardTitle =>
      _style(AppFontSizes.body, AppFontWeights.semiBold);

  static TextStyle get body =>
      _style(AppFontSizes.body, AppFontWeights.regular);

  static TextStyle get bodyStrong =>
      _style(AppFontSizes.body, AppFontWeights.semiBold);

  static TextStyle get description => _style(
    AppFontSizes.description,
    AppFontWeights.regular,
    color: AppColors.textMuted,
  );

  static TextStyle get inputLabel => _style(
    AppFontSizes.description,
    AppFontWeights.medium,
    height: AppLineHeights.label,
    color: AppColors.textMuted,
  );

  static TextStyle get inputValue =>
      _style(AppFontSizes.body, AppFontWeights.medium);

  static TextStyle get inputHint => _style(
    AppFontSizes.body,
    AppFontWeights.regular,
    color: AppColors.textMuted,
  );

  static TextStyle get button => _style(
    AppFontSizes.body,
    AppFontWeights.semiBold,
    height: AppLineHeights.label,
  );

  static TextStyle get dialogTitle => _style(
    AppFontSizes.subtitle,
    AppFontWeights.bold,
    height: AppLineHeights.heading,
  );

  static TextStyle get dialogContent => _style(
    AppFontSizes.body,
    AppFontWeights.regular,
    color: AppColors.textMuted,
  );

  static TextStyle get tableHeader => _style(
    AppFontSizes.caption,
    AppFontWeights.semiBold,
    height: AppLineHeights.label,
  );

  static TextStyle get tableCell => _style(
    AppFontSizes.caption,
    AppFontWeights.regular,
    height: AppLineHeights.label,
  );

  static TextStyle get statValue => _style(
    AppFontSizes.title,
    AppFontWeights.bold,
    height: AppLineHeights.heading,
  );

  static TextStyle get statValueLarge => _style(
    AppFontSizes.stat,
    AppFontWeights.bold,
    height: AppLineHeights.heading,
  );

  static TextStyle get error => _style(
    AppFontSizes.caption,
    AppFontWeights.medium,
    height: AppLineHeights.label,
    color: AppColors.red,
  );

  static TextStyle get helper => _style(
    AppFontSizes.caption,
    AppFontWeights.regular,
    height: AppLineHeights.label,
    color: AppColors.textMuted,
  );

  static TextStyle get caption => _style(
    AppFontSizes.caption,
    AppFontWeights.regular,
    height: AppLineHeights.label,
  );

  static TextStyle get label => _style(
    AppFontSizes.small,
    AppFontWeights.medium,
    height: AppLineHeights.label,
  );
}
