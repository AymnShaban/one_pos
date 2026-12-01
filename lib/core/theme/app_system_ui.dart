import 'package:flutter/services.dart';

import '../constants/app_colors.dart';

abstract final class AppSystemUi {
  static const SystemUiOverlayStyle appDefault = SystemUiOverlayStyle(
    statusBarColor: AppColors.whiteColor,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  );

  static const SystemUiOverlayStyle onBrand = SystemUiOverlayStyle(
    statusBarColor: AppColors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemStatusBarContrastEnforced: false,
  );
}
