import 'package:flutter/material.dart';

import '../constant/app_colors.dart';
import '../widgets/feedback/feedback.dart';

extension ContextExtensions on BuildContext {
  double get screenHeight => MediaQuery.of(this).size.height;

  double get screenWidth => MediaQuery.of(this).size.width;

  ThemeData get theme => Theme.of(this);

  TextTheme get textTheme => Theme.of(this).textTheme;

  bool get isKeyboardVisible => MediaQuery.of(this).viewInsets.bottom != 0;

  double get keyboardHeight => MediaQuery.of(this).viewInsets.bottom;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  Orientation get orientation => MediaQuery.of(this).orientation;
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  TextDirection get textDirection =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;
  TextDirection get oppositeTextDirection =>
      !isArabic ? TextDirection.rtl : TextDirection.ltr;

  FocusScopeNode get foucsScopeNode => FocusScope.of(this);

  /// Error SnackBar (AppColors red on redBg). Routed through [AppSnackBar].
  void showErrorMessage(String message) {
    AppSnackBar.show(this, message, type: AppSnackBarType.error);
  }

  /// Success SnackBar, shown after the current frame (as before). [color] and
  /// [icon] are kept for source compatibility; styling now comes from
  /// [AppSnackBar] (the old version rendered white text on a white bar).
  void showSuccessMessage(
    String message, {
    Color color = AppColors.green,
    IconData icon = Icons.check_circle,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AppSnackBar.show(
        this,
        message,
        type: AppSnackBarType.success,
        duration: const Duration(seconds: 2),
      );
    });
  }

  /// Success dialog (previously white text on a white dialog).
  void showSuccessDialog(String text) {
    AppDialog.info(
      this,
      message: text,
      icon: Icons.check_circle_rounded,
      iconColor: AppColors.green,
    );
  }

  void showTopSnackBar({
    required Widget child,
    required Color backgroundColor,
    IconData icon = Icons.error,
    Duration duration = const Duration(seconds: 2),
  }) {
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        left: 16,
        right: 16,
        top: MediaQuery.of(context).padding.top + 10,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    );

    Overlay.of(this).insert(overlayEntry);

    Future.delayed(duration, () {
      overlayEntry.remove();
    });
  }

  /// Loading dialog, now the shared [AppDialog.loading].
  void showLoadingDialog({
    String? message,
    bool canPop = false,
    bool barrierDismissible = false,
  }) {
    AppDialog.loading(
      this,
      message: message,
      canPop: canPop,
      barrierDismissible: barrierDismissible,
    );
  }
}
