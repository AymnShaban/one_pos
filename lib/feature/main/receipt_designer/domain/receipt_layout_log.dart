import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../data/models/receipt_template.dart';

/// Diagnostics for the receipt layout pipeline (designer save ↔ print load).
///
/// * [error] is ALWAYS recorded (via `dart:developer`, visible in DevTools /
///   logcat in every build mode) — a saved layout that cannot be read must
///   never silently become the default.
/// * [trace] (layout fingerprints at save and print time) only runs in debug
///   builds, so it costs nothing in release.
///
/// Tests can observe both through [listener].
class ReceiptLayoutLog {
  const ReceiptLayoutLog._();

  static const String _name = 'receipt_layout';

  /// Test hook: receives every message (level, text).
  static void Function(String level, String message)? listener;

  static void error(String message) {
    developer.log(message, name: _name, level: 1000);
    if (kDebugMode) debugPrint('[$_name] ERROR $message');
    listener?.call('error', message);
  }

  static void warn(String message) {
    developer.log(message, name: _name, level: 900);
    listener?.call('warn', message);
  }

  /// Debug-only fingerprint of [t] tagged with [stage] (e.g. `save`, `print`):
  /// paper width, spacing, style and the row → column → element order, so the
  /// layout saved can be proven identical to the layout printed.
  static void trace(String stage, ReceiptTemplate t) {
    if (!kDebugMode && listener == null) return;
    final msg = '$stage ${fingerprint(t)}';
    if (kDebugMode) debugPrint('[$_name] $msg');
    listener?.call('trace', msg);
  }

  static String fingerprint(ReceiptTemplate t) {
    final rows = t.rows
        .map(
          (r) => r.columns
              .map(
                (c) => c.elements
                    .map((e) => e.visible ? e.id : '(${e.id})')
                    .join(','),
              )
              .join(' | '),
        )
        .join(' / ');
    return 'paper=${t.paperWidth.name} style=${t.style.name} '
        'spacing=${t.elementSpacing} hash=${t.encode().hashCode} rows=[$rows]';
  }
}
