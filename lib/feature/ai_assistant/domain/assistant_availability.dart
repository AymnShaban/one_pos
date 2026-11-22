import 'package:flutter/foundation.dart';

/// Whether the AI assistant can be offered on this device / session.
///
/// firebase_ai, genkit_firebase_ai and flutter_ai_toolkit declare only
/// android, ios, macos and web (verified in their pubspecs), so Windows /
/// Linux desktop builds never show the entry point.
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

  /// All conditions for showing the entry point.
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
