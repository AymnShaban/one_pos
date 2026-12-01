import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  static const double height = 54;
  static const BorderRadius _radius = BorderRadius.all(Radius.circular(16));

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null || isLoading;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: _radius,
        color: enabled ? null : AppColors.buttonDisabled,
        gradient: enabled ? AppColors.primaryButtonGradient : null,
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: AppColors.mainAppColor.withValues(alpha: 0.32),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ]
            : const [],
      ),
      child: isLoading
          ? const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.6,
                  color: AppColors.whiteColor,
                ),
              ),
            )
          : ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.transparent,
                disabledBackgroundColor: AppColors.transparent,
                shadowColor: AppColors.transparent,
                foregroundColor: AppColors.whiteColor,
                elevation: 0,
                minimumSize: const Size.fromHeight(height),
                shape: const RoundedRectangleBorder(borderRadius: _radius),
              ),
              child: Text(
                label,
                style: AppTextTheme.body1Bold.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: enabled
                      ? AppColors.whiteColor
                      : AppColors.buttonDisabledText,
                ),
              ),
            ),
    );
  }
}
