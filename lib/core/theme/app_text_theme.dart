import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constant/app_colors.dart';

abstract interface class AppTextTheme {
  static final TextStyle _baseStyle = TextStyle(
    fontFamily: 'Cairo',
    //fontFamily: 'Hacen',
    // letterSpacing: 0.5,
    height: 1.5,
    color: AppColors.black,
  );

  static TextStyle get heading1 =>
      _baseStyle.copyWith(fontSize: 24.sp, fontWeight: FontWeight.bold);

  static TextStyle get heading2 =>
      _baseStyle.copyWith(fontSize: 18.sp, fontWeight: FontWeight.bold);

  static TextStyle get body1 => _baseStyle.copyWith(fontSize: 16.sp);
  static TextStyle get body1Bold =>
      _baseStyle.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w900);

  static TextStyle get body2 => _baseStyle.copyWith(fontSize: 14.sp);
  static TextStyle get body2Bold =>
      _baseStyle.copyWith(fontSize: 14.sp, fontWeight: FontWeight.bold);

  static TextStyle get caption => _baseStyle.copyWith(fontSize: 12.sp);
  static TextStyle get captionBold =>
      _baseStyle.copyWith(fontSize: 12.sp, fontWeight: FontWeight.bold);

  static TextStyle get bodyLarge => _baseStyle.copyWith(fontSize: 30.sp);

  static TextStyle get bodyMedium => _baseStyle.copyWith(fontSize: 25.sp);

  static TextStyle get bodySmall => _baseStyle.copyWith(fontSize: 14.sp);

  static TextStyle get labelLarge => _baseStyle.copyWith(fontSize: 14.sp);

  static TextStyle get labelMedium => _baseStyle.copyWith(fontSize: 12.sp);
  static TextStyle get labelSmall6 => _baseStyle.copyWith(fontSize: 6.sp);
  static TextStyle get labelSmall8 => _baseStyle.copyWith(fontSize: 8.sp);
  static TextStyle get labelSmall9 => _baseStyle.copyWith(fontSize: 9.sp);
  static TextStyle get labelSmall9Bold =>
      _baseStyle.copyWith(fontSize: 9.sp, fontWeight: FontWeight.bold);
  static TextStyle get labelMedium11 => _baseStyle.copyWith(fontSize: 11.sp);
  static TextStyle get labelMedium11Bold =>
      _baseStyle.copyWith(fontSize: 11.sp, fontWeight: FontWeight.bold);
  static TextStyle get labelSmall => _baseStyle.copyWith(fontSize: 10.sp);
  static TextStyle get titleLarge => _baseStyle.copyWith(fontSize: 22.sp);
  static TextStyle get titleLargeBold =>
      _baseStyle.copyWith(fontSize: 22.sp, fontWeight: FontWeight.bold);

  static TextStyle get titleMedium => _baseStyle.copyWith(fontSize: 20.sp);

  static TextStyle get titleSmall => _baseStyle.copyWith(fontSize: 18.sp);
  static TextStyle get titleSmallBold =>
      _baseStyle.copyWith(fontSize: 18.sp, fontWeight: FontWeight.bold);

  static TextStyle get displayLarge => _baseStyle.copyWith(fontSize: 34.sp);

  static TextStyle get displayMedium => _baseStyle.copyWith(fontSize: 28.sp);

  static TextStyle get displaySmall => _baseStyle.copyWith(fontSize: 22.sp);

  static TextStyle get headlineLarge =>
      _baseStyle.copyWith(fontSize: 35.sp, fontWeight: FontWeight.bold);

  static TextStyle get headlineMedium => _baseStyle.copyWith(fontSize: 28.sp);

  static TextStyle get headlineSmall => _baseStyle.copyWith(fontSize: 24.sp);

  /// Material text slots for `ThemeData.textTheme`: what built-in widgets and
  /// any `Text` without an explicit style use (DefaultTextStyle = bodyMedium,
  /// ListTile title = bodyLarge, inputs = bodyLarge, ...). Modest phone sizes
  /// (body 14, titles 16–18, small 12, headings 20–22); the device scale
  /// (`AppFontScale`, via `.sp`) enlarges them on tablets.
  ///
  /// The named styles above (bodyMedium = 25sp, headlineLarge = 35sp, ...) are
  /// left unchanged for the widgets that reference them directly.
  static TextTheme get materialTextTheme => TextTheme(
    displayLarge: _baseStyle.copyWith(
      fontSize: 28.sp,
      fontWeight: FontWeight.bold,
    ),
    displayMedium: _baseStyle.copyWith(
      fontSize: 24.sp,
      fontWeight: FontWeight.bold,
    ),
    displaySmall: _baseStyle.copyWith(
      fontSize: 22.sp,
      fontWeight: FontWeight.bold,
    ),
    headlineLarge: _baseStyle.copyWith(
      fontSize: 22.sp,
      fontWeight: FontWeight.bold,
    ),
    headlineMedium: _baseStyle.copyWith(
      fontSize: 20.sp,
      fontWeight: FontWeight.bold,
    ),
    headlineSmall: _baseStyle.copyWith(
      fontSize: 18.sp,
      fontWeight: FontWeight.bold,
    ),
    titleLarge: _baseStyle.copyWith(
      fontSize: 18.sp,
      fontWeight: FontWeight.bold,
    ),
    titleMedium: _baseStyle.copyWith(
      fontSize: 16.sp,
      fontWeight: FontWeight.w600,
    ),
    titleSmall: _baseStyle.copyWith(
      fontSize: 14.sp,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: _baseStyle.copyWith(fontSize: 16.sp),
    bodyMedium: _baseStyle.copyWith(fontSize: 14.sp),
    bodySmall: _baseStyle.copyWith(fontSize: 12.sp),
    labelLarge: _baseStyle.copyWith(
      fontSize: 14.sp,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: _baseStyle.copyWith(fontSize: 12.sp),
    labelSmall: _baseStyle.copyWith(fontSize: 11.sp),
  );
}
