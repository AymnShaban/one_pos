import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import 'models/receipt_template.dart';

class ReceiptLayoutLog {
  const ReceiptLayoutLog._();

  static const String _name = 'receipt_layout';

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
