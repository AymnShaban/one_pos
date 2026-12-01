import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';

extension CappedScreenSize on num {
  static const double maxScale = 1.15;

  double get cw => toDouble() * math.min(ScreenUtil().scaleWidth, maxScale);

  double get ch => toDouble() * math.min(ScreenUtil().scaleHeight, maxScale);

  double get cr =>
      toDouble() *
      math.min(
        math.min(ScreenUtil().scaleWidth, ScreenUtil().scaleHeight),
        maxScale,
      );
}
