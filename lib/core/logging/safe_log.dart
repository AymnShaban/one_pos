import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Diagnostics logging that is visible in **Release** builds.
///
/// `dart:developer.log` only reaches the VM service, which does not exist in
/// Release, so those lines never appear in Logcat. This writes through
/// [debugPrint] (→ Android Logcat tag `flutter`, also in Release) with a fixed
/// prefix so it can be filtered:
///
/// ```
/// adb logcat -s flutter | findstr OnePosDiag      (Windows)
/// adb logcat -s flutter | grep OnePosDiag         (macOS / Linux)
/// ```
///
/// Callers must pass only non-sensitive text (status, codes, categories).
/// As a second line of defence every line is redacted: anything token- or
/// key-shaped (`key=`, `token=`, `Bearer`, `AIza…`, long base64/JWT-like runs)
/// is replaced and the line is bounded.
class SafeLog {
  const SafeLog._();

  static const String prefix = 'OnePosDiag';

  static void info(String tag, String message, {StackTrace? stackTrace}) {
    final line = redact(message);
    debugPrint('[$prefix][$tag] $line');
    if (kDebugMode) {
      // Stack traces only in debug (they can be long and are not needed in
      // Release diagnostics).
      developer.log(line, name: tag, stackTrace: stackTrace);
    }
  }

  static final RegExp _keyLike = RegExp(
    r'(key=|token=|Bearer |AIza)[A-Za-z0-9_\-\.]+',
  );

  /// JWTs / App Check tokens / API keys: long runs without spaces.
  static final RegExp _longOpaque = RegExp(r'[A-Za-z0-9_\-=]{40,}');

  @visibleForTesting
  static String redact(String s, {int maxLength = 300}) {
    var out = s.replaceAll(RegExp(r'\s+'), ' ');
    out = out.replaceAllMapped(_keyLike, (m) => '${m[1]}<redacted>');
    out = out.replaceAll(_longOpaque, '<redacted>');
    return out.length > maxLength ? '${out.substring(0, maxLength)}…' : out;
  }
}
