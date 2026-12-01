import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

class SafeLog {
  const SafeLog._();

  static const String prefix = 'OnePosDiag';

  static void info(String tag, String message, {StackTrace? stackTrace}) {
    final line = redact(message);
    debugPrint('[$prefix][$tag] $line');
    if (kDebugMode) {
      developer.log(line, name: tag, stackTrace: stackTrace);
    }
  }

  static final RegExp _keyLike = RegExp(
    r'(key=|token=|Bearer |AIza)[A-Za-z0-9_\-\.]+',
  );

  static final RegExp _longOpaque = RegExp(r'[A-Za-z0-9_\-=]{40,}');

  static String redact(String s, {int maxLength = 300}) {
    var out = s.replaceAll(RegExp(r'\s+'), ' ');
    out = out.replaceAllMapped(_keyLike, (m) => '${m[1]}<redacted>');
    out = out.replaceAll(_longOpaque, '<redacted>');
    return out.length > maxLength ? '${out.substring(0, maxLength)}…' : out;
  }
}
