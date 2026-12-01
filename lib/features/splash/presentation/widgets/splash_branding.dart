import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../auth/presentation/widgets/auth_ui/auth_ui.dart';

class SplashBranding extends StatelessWidget {
  const SplashBranding({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AuthLogo(size: 124, glow: true),
        const SizedBox(height: 36),
        Text(
          'The One Ai',
          textDirection: TextDirection.ltr,
          style: AppTextTheme.heading1.copyWith(
            color: AppColors.whiteColor,
            fontSize: 30.sp,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'by The One System',
          textDirection: TextDirection.ltr,
          style: AppTextTheme.body2.copyWith(
            color: AppColors.whiteColor.withValues(alpha: 0.75),
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}
