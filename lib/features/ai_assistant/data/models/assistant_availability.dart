import 'package:flutter/foundation.dart';

class AssistantAvailability {
  const AssistantAvailability._();

  static bool platformSupported({
    bool isWeb = kIsWeb,
    TargetPlatform? platform,
  }) {
    if (isWeb) return true;
    switch (platform ?? defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return true;
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return false;
    }
  }

  static bool isAvailable({
    required bool firebaseReady,
    required bool isAuthenticated,
    bool isWeb = kIsWeb,
    TargetPlatform? platform,
  }) =>
      firebaseReady &&
      isAuthenticated &&
      platformSupported(isWeb: isWeb, platform: platform);
}
