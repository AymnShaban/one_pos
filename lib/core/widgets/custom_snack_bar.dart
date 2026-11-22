import 'package:flutter/material.dart';

import 'feedback/app_snack_bar.dart';

export 'feedback/app_snack_bar.dart' show AppSnackBarType;

/// Legacy entry point kept for its 45+ call sites; now styled by
/// [AppSnackBar] (AppColors, floating, RTL-aware, clears the previous one).
void showCustomSnackBar(
  BuildContext context,
  String text, {
  AppSnackBarType type = AppSnackBarType.info,
}) {
  if (!context.mounted) return;
  AppSnackBar.show(context, text, type: type);
}
