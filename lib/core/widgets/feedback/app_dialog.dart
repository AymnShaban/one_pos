import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../constant/app_colors.dart';
import '../../theme/app_text_theme.dart';

/// Reusable dialogs. Shape, background, max width (tablets) and text colors
/// come from the app's `DialogThemeData`; these helpers only add structure
/// (optional icon, actions, destructive styling) and keep content scrollable
/// for small screens / an open keyboard.
abstract final class AppDialog {
  /// Confirmation dialog. Resolves `true` only when the user confirms.
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    String? message,
    String? confirmLabel,
    String? cancelLabel,
    bool destructive = false,
    IconData? icon,
    bool barrierDismissible = true,
  }) async {
    final accent = destructive ? AppColors.red : AppColors.mainAppColor;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('app_confirm_dialog'),
        scrollable: true,
        icon: icon == null ? null : _iconBadge(icon, accent),
        title: Text(title, textAlign: TextAlign.center),
        content: message == null
            ? null
            : Text(message, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('app_dialog_cancel'),
                  onPressed: () => Navigator.of(ctx).pop(false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textMuted,
                    side: const BorderSide(color: AppColors.line),
                  ),
                  child: Text(cancelLabel ?? 'common.cancel'.tr()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const ValueKey('app_dialog_confirm'),
                  onPressed: () => Navigator.of(ctx).pop(true),
                  style: FilledButton.styleFrom(backgroundColor: accent),
                  child: Text(confirmLabel ?? 'common.confirm'.tr()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Informational / alert dialog with a single dismiss button.
  static Future<void> info(
    BuildContext context, {
    String? title,
    required String message,
    String? okLabel,
    IconData? icon,
    Color? iconColor,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('app_info_dialog'),
        scrollable: true,
        icon: icon == null
            ? null
            : _iconBadge(icon, iconColor ?? AppColors.mainAppColor),
        title: title == null ? null : Text(title, textAlign: TextAlign.center),
        content: Text(message, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(okLabel ?? 'common.ok'.tr()),
            ),
          ),
        ],
      ),
    );
  }

  /// Non-dismissible loading dialog. Close it with `Navigator.pop(context)`.
  static Future<void> loading(
    BuildContext context, {
    String? message,
    bool canPop = false,
    bool barrierDismissible = false,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => PopScope(
        canPop: canPop,
        child: AlertDialog(
          key: const ValueKey('app_loading_dialog'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: AppColors.mainAppColor),
              const SizedBox(height: 16),
              Text(
                message ?? 'common.loading'.tr(),
                textAlign: TextAlign.center,
                style: AppTextTheme.body2.copyWith(color: AppColors.textDark),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _iconBadge(IconData icon, Color color) => Container(
    width: 56,
    height: 56,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      shape: BoxShape.circle,
    ),
    child: Icon(icon, color: color, size: 30),
  );
}
