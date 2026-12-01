import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_system_ui.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../auth/presentation/widgets/auth_ui/auth_ui.dart';
import '../../data/datasources/splash_patch_checker.dart';
import '../manager/splash_destination_resolver.dart';
import '../widgets/splash_routes.dart';
import '../widgets/splash_branding.dart';
import '../widgets/splash_status_pill.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const Duration _minDisplay = Duration(milliseconds: 600);

  bool _downloadingPatch = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final minDisplay = Future<void>.delayed(_minDisplay);
    final patchCheck = SplashPatchChecker().run(
      onDownloading: () {
        if (mounted) setState(() => _downloadingPatch = true);
      },
    );
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;

    final (destination, _, _) = await (
      const SplashDestinationResolver().resolve(context),
      patchCheck,
      minDisplay,
    ).wait;
    if (!mounted) return;

    Navigator.pushReplacement(context, splashRouteFor(context, destination));
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.onBrand,
      child: Scaffold(
        backgroundColor: AppColors.brandDark,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: AppColors.authGradientVertical,
          ),
          child: Stack(
            children: [
              const Positioned.fill(
                child: AuthSquaresPattern(grids: AuthSquaresPattern.splash),
              ),
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: padding.top,
                    bottom: padding.bottom + 40,
                  ),
                  child: Column(
                    children: [
                      const Spacer(flex: 5),
                      const SplashBranding(),
                      const Spacer(flex: 7),
                      SplashStatusPill(
                        text:
                            (_downloadingPatch
                                    ? 'splash.downloading_update'
                                    : 'splash.checking_updates')
                                .tr(),
                      ),
                      const SizedBox(height: 18),
                      AppVersionText(
                        style: AppTextTheme.caption.copyWith(
                          color: AppColors.whiteColor.withValues(alpha: 0.6),
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
