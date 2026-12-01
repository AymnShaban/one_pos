import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';

class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  static const Locale _arabic = Locale('ar');
  static const Locale _english = Locale('en');

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == _arabic.languageCode;
    return TextFieldTapRegion(
      child: HeaderGlassButton(
        onTap: () => context.setLocale(isArabic ? _english : _arabic),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isArabic ? 'English' : 'العربية',
              style: AppTextTheme.captionBold.copyWith(
                color: AppColors.whiteColor,
                fontSize: 13.sp,
                height: 1.2,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.language_rounded,
              color: AppColors.whiteColor,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HeaderGlassButton(
      onTap: onTap,
      width: 40,
      child: Icon(icon, color: AppColors.whiteColor, size: 20),
    );
  }
}

class HeaderGlassButton extends StatelessWidget {
  const HeaderGlassButton({
    super.key,
    required this.onTap,
    required this.child,
    this.width,
    this.padding = EdgeInsets.zero,
  });

  final VoidCallback onTap;
  final Widget child;
  final double? width;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.whiteColor.withValues(alpha: 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.whiteColor.withValues(alpha: 0.22)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: width,
          height: 40,
          padding: padding,
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}
