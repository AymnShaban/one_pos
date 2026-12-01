import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../theme/app_text_theme.dart';
import '../language/custom_language.dart';

enum AppSnackBarType { success, error, warning, info }

abstract final class AppSnackBar {
  static ({Color fg, Color bg, IconData icon}) palette(AppSnackBarType type) =>
      switch (type) {
        AppSnackBarType.success => (
          fg: AppColors.green,
          bg: AppColors.greenBg,
          icon: Icons.check_circle_rounded,
        ),
        AppSnackBarType.error => (
          fg: AppColors.red,
          bg: AppColors.redBg,
          icon: Icons.error_rounded,
        ),
        AppSnackBarType.warning => (
          fg: AppColors.amber,
          bg: AppColors.amberBg,
          icon: Icons.warning_amber_rounded,
        ),
        AppSnackBarType.info => (
          fg: AppColors.blue,
          bg: AppColors.blueBg,
          icon: Icons.info_rounded,
        ),
      };

  static SnackBar build(
    String message, {
    AppSnackBarType type = AppSnackBarType.info,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
    EdgeInsetsGeometry? margin,
  }) {
    final p = palette(type);
    return SnackBar(
      key: ValueKey('app_snack_${type.name}'),
      backgroundColor: p.bg,
      elevation: 2,
      duration: duration,
      behavior: SnackBarBehavior.floating,
      margin: margin,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: p.fg.withValues(alpha: 0.35)),
      ),
      action: action,
      content: Row(
        children: [
          Icon(p.icon, color: p.fg, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppTextTheme.body2.copyWith(
                color: AppColors.textDark,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void show(
    BuildContext? context,
    String message, {
    AppSnackBarType type = AppSnackBarType.info,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
    EdgeInsetsGeometry? margin,
  }) {
    final messenger =
        (context != null && context.mounted
            ? ScaffoldMessenger.maybeOf(context)
            : null) ??
        NavigationService.scaffoldMessengerKey.currentState;
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        build(
          message,
          type: type,
          duration: duration,
          action: action,
          margin: margin,
        ),
      );
  }

  static void success(BuildContext? context, String message) =>
      show(context, message, type: AppSnackBarType.success);
  static void error(BuildContext? context, String message) =>
      show(context, message, type: AppSnackBarType.error);
  static void warning(BuildContext? context, String message) =>
      show(context, message, type: AppSnackBarType.warning);
  static void info(BuildContext? context, String message) =>
      show(context, message, type: AppSnackBarType.info);
}
