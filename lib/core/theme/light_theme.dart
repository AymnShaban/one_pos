import 'package:flutter/material.dart';

import '../constant/app_colors.dart';
import 'app_text_theme.dart';

mixin AppThemeData on ThemeData {
  /// Max width of dialogs so they don't stretch edge-to-edge on tablets.
  static const double dialogMaxWidth = 460;

  static ThemeData light(BuildContext context) => ThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.mainAppColor,
    primaryColorLight: AppColors.mainAppColor,
    // Built-in widgets (date picker, switches, progress, focus) use the
    // brand color instead of Material's default purple seed.
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.mainAppColor,
      primary: AppColors.mainAppColor,
      onPrimary: AppColors.whiteColor,
      surface: AppColors.whiteColor,
      onSurface: AppColors.textDark,
      error: AppColors.red,
      outline: AppColors.line,
      outlineVariant: AppColors.line,
    ),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: AppBarTheme(
      iconTheme: IconThemeData(color: AppColors.mainAppColor),
      backgroundColor: Colors.white,
      // Was headlineLarge (35sp) for any AppBar title without its own style.
      titleTextStyle: AppTextTheme.titleSmallBold.copyWith(
        color: AppColors.textDark,
      ),
      surfaceTintColor: Colors.white,
      elevation: 0,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Colors.teal,
      selectionColor: Colors.teal,
      selectionHandleColor: Colors.teal,
    ),
    fontFamily: 'Alexandria',
    // Modest Material slots (default Text, ListTile, inputs, dialogs).
    // Previously these mapped to the large named styles (bodyMedium 25sp,
    // bodyLarge 30sp, headlineLarge 35sp), oversizing every unstyled Text.
    textTheme: AppTextTheme.materialTextTheme,

    inputDecorationTheme: InputDecorationTheme(
      // Was 20sp; field error text is now caption-sized (same color).
      errorStyle: AppTextTheme.caption.copyWith(color: AppColors.mainAppColor),
    ),
    iconTheme: IconThemeData(color: AppColors.mainAppColor),

    // ── Dialogs ────────────────────────────────────────────────────────
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.whiteColor,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shadowColor: AppColors.textDark.withValues(alpha: 0.18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.line),
      ),
      constraints: const BoxConstraints(maxWidth: dialogMaxWidth),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      iconColor: AppColors.mainAppColor,
      titleTextStyle: AppTextTheme.body1Bold.copyWith(
        color: AppColors.textDark,
      ),
      contentTextStyle: AppTextTheme.body2.copyWith(
        color: AppColors.textMuted,
        height: 1.5,
      ),
    ),

    // ── SnackBars (raw SnackBars inherit this; AppSnackBar adds types) ─
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.textDark,
      contentTextStyle: AppTextTheme.body2.copyWith(
        color: AppColors.whiteColor,
      ),
      actionTextColor: AppColors.backgroundColor2,
      closeIconColor: AppColors.textMuted,
      elevation: 2,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),

    // ── Bottom sheets ─────────────────────────────────────────────────
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.whiteColor,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),

    // ── Buttons (dialog actions and anything not styling itself) ──────
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.mainAppColor,
        textStyle: AppTextTheme.body2Bold,
        minimumSize: const Size(64, 44),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.mainAppColor,
        foregroundColor: AppColors.whiteColor,
        textStyle: AppTextTheme.body2Bold,
        minimumSize: const Size(64, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.mainAppColor,
        side: const BorderSide(color: AppColors.mainAppColor),
        textStyle: AppTextTheme.body2Bold,
        minimumSize: const Size(64, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? AppColors.whiteColor : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? AppColors.mainAppColor : null,
      ),
    ),
  );
}
