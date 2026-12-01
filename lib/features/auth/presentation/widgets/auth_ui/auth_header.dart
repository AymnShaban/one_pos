import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import 'auth_logo.dart';
import 'auth_squares_pattern.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    this.leading,
    this.trailing,
    required this.title,
    this.subtitle,
    this.height = 280,
  });

  static const double defaultHeight = 280;

  final Widget? leading;

  final Widget? trailing;
  final String title;

  final Widget? subtitle;
  final double height;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      height: height + topInset,
      decoration: const BoxDecoration(
        gradient: AppColors.authGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned.fill(
            child: AuthSquaresPattern(grids: AuthSquaresPattern.header),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, topInset + 16, 20, 0),
            child: Column(
              children: [
                SizedBox(
                  height: 40,
                  child: Row(children: [?leading, const Spacer(), ?trailing]),
                ),
                const SizedBox(height: 8),
                const AuthLogo(size: 62),
                const SizedBox(height: 14),
                Text(
                  title,
                  maxLines: 1,
                  style: AppTextTheme.heading1.copyWith(
                    color: AppColors.whiteColor,
                    fontSize: 24.sp,
                    height: 1.25,
                  ),
                ),
                if (subtitle != null) ...[const SizedBox(height: 6), subtitle!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AuthHeaderSubtitle extends StatelessWidget {
  const AuthHeaderSubtitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextTheme.body2.copyWith(
        color: AppColors.whiteColor.withValues(alpha: 0.85),
        fontSize: 13.sp,
        height: 1.3,
      ),
    );
  }
}
