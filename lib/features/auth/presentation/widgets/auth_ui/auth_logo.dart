import 'package:flutter/material.dart';

import '../../../../../core/constants/app_assets.dart';
import '../../../../../core/constants/app_colors.dart';

class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key, this.size = 92, this.glow = false});

  final double size;

  final bool glow;

  @override
  Widget build(BuildContext context) {
    final framePadding = size * 0.08;
    final frameSize = size + framePadding * 2;
    final frame = Container(
      width: frameSize,
      height: frameSize,
      padding: EdgeInsets.all(framePadding),
      decoration: BoxDecoration(
        color: AppColors.whiteColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(frameSize * 0.28),
        border: Border.all(color: AppColors.whiteColor.withValues(alpha: 0.22)),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandDark.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.24),
        child: Image.asset(AppAssets.appLogo, fit: BoxFit.cover),
      ),
    );
    if (!glow) return frame;
    final glowSize = frameSize * 2.6;
    return SizedBox(
      width: frameSize,
      height: frameSize,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            left: (frameSize - glowSize) / 2,
            top: (frameSize - glowSize) / 2,
            width: glowSize,
            height: glowSize,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.whiteColor.withValues(alpha: 0.22),
                      AppColors.whiteColor.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          frame,
        ],
      ),
    );
  }
}
