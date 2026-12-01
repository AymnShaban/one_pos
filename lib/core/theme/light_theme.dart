import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'app_text_theme.dart';
import 'app_typography.dart';

mixin AppThemeData on ThemeData {
  static const double dialogMaxWidth = 460;

  static ThemeData light(BuildContext context) => ThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.mainAppColor,
    primaryColorLight: AppColors.mainAppColor,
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
      iconTheme: const IconThemeData(color: AppColors.mainAppColor),
      backgroundColor: Colors.white,
      titleTextStyle: AppTypography.appBarTitle,
      surfaceTintColor: Colors.white,
      elevation: 0,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Colors.teal,
      selectionColor: Colors.teal,
      selectionHandleColor: Colors.teal,
    ),
    fontFamily: AppTypography.fontFamily,
    textTheme: AppTextTheme.materialTextTheme,

    inputDecorationTheme: InputDecorationTheme(
      labelStyle: AppTypography.inputLabel,
      floatingLabelStyle: AppTypography.inputLabel.copyWith(
        color: AppColors.mainAppColor,
      ),
      hintStyle: AppTypography.inputHint,
      helperStyle: AppTypography.helper,
      errorStyle: AppTypography.error.copyWith(color: AppColors.mainAppColor),
    ),
    listTileTheme: ListTileThemeData(
      titleTextStyle: AppTypography.cardTitle,
      subtitleTextStyle: AppTypography.helper,
    ),
    tabBarTheme: TabBarThemeData(
      labelStyle: AppTypography.button,
      unselectedLabelStyle: AppTypography.button.copyWith(
        fontWeight: AppFontWeights.medium,
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(textStyle: AppTypography.inputValue),
    dropdownMenuTheme: DropdownMenuThemeData(
      textStyle: AppTypography.inputValue,
    ),
    chipTheme: ChipThemeData(labelStyle: AppTypography.label),
    tooltipTheme: TooltipThemeData(
      textStyle: AppTypography.caption.copyWith(color: AppColors.whiteColor),
    ),
    dataTableTheme: DataTableThemeData(
      headingTextStyle: AppTypography.tableHeader,
      dataTextStyle: AppTypography.tableCell,
    ),
    iconTheme: const IconThemeData(color: AppColors.mainAppColor),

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
      titleTextStyle: AppTypography.dialogTitle,
      contentTextStyle: AppTypography.dialogContent,
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.textDark,
      contentTextStyle: AppTypography.body.copyWith(
        color: AppColors.whiteColor,
      ),
      actionTextColor: AppColors.backgroundColor2,
      closeIconColor: AppColors.textMuted,
      elevation: 2,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),

    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.whiteColor,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.mainAppColor,
        textStyle: AppTypography.button,
        minimumSize: const Size(64, 44),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.mainAppColor,
        foregroundColor: AppColors.whiteColor,
        textStyle: AppTypography.button,
        minimumSize: const Size(64, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.mainAppColor,
        side: const BorderSide(color: AppColors.mainAppColor),
        textStyle: AppTypography.button,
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
