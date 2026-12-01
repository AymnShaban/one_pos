import 'package:flutter/widgets.dart';

void resetNavigationTo(
  GlobalKey<NavigatorState> navigatorKey,
  Route<Object?> Function() routeBuilder,
) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    navigatorKey.currentState?.pushAndRemoveUntil(
      routeBuilder(),
      (route) => false,
    );
  });
}
