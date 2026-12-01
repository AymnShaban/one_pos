import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class HardwareScannerChannel {
  static const _channel = EventChannel('com.example.one_pos/scanner');

  const HardwareScannerChannel._();

  static StreamSubscription<dynamic> listen(ValueChanged<String> onBarcode) {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return const Stream<dynamic>.empty().listen(null);
    }
    return _channel.receiveBroadcastStream().listen(
      (dynamic barcode) {
        if (barcode is! String) return;
        final trimmed = barcode.trim();
        if (trimmed.isEmpty) return;
        onBarcode(trimmed);
      },
      onError: (dynamic error) {
        debugPrint('Scanner channel error: $error');
      },
      cancelOnError: false,
    );
  }
}
