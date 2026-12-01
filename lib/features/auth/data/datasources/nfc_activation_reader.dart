import 'dart:convert';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, visibleForTesting;
import 'package:nfc_manager/nfc_manager.dart';

enum NfcReadStatus { unavailable, unreadable, error }

class NfcActivationReader {
  NfcActivationReader({NfcManager? manager}) : _manager = manager;

  final NfcManager? _manager;
  NfcManager get _nfc => _manager ?? NfcManager.instance;

  bool _active = false;

  int _generation = 0;

  bool get isScanning => _active;

  Future<bool> isAvailable() async {
    try {
      return await _nfc.isAvailable();
    } catch (_) {
      return false;
    }
  }

  Future<void> start({
    required void Function(String raw) onRead,
    required void Function(NfcReadStatus status) onError,
  }) async {
    if (_active) return;
    _active = true;
    final gen = ++_generation;
    bool current() => gen == _generation && _active;
    try {
      await _nfc.startSession(
        pollingOptions: pollingOptionsFor(defaultTargetPlatform),
        onDiscovered: (NfcTag tag) async {
          if (!current()) return;
          try {
            final text = decodeMessage(Ndef.from(tag)?.cachedMessage);
            if (text == null || text.isEmpty) {
              onError(NfcReadStatus.unreadable);
            } else {
              onRead(text);
            }
          } catch (_) {
            onError(NfcReadStatus.error);
          } finally {
            await stop();
          }
        },
        onError: (NfcError error) async {
          if (!current()) return;
          _active = false;
          onError(NfcReadStatus.error);
        },
      );
    } catch (_) {
      if (gen == _generation) _active = false;
      onError(NfcReadStatus.error);
      return;
    }
    if (gen != _generation) {
      await _stopPlatformSession();
    }
  }

  @visibleForTesting
  static Set<NfcPollingOption>? pollingOptionsFor(TargetPlatform platform) =>
      platform == TargetPlatform.iOS
      ? const {NfcPollingOption.iso14443, NfcPollingOption.iso15693}
      : null;

  Future<void> stop() async {
    _generation++;
    if (!_active) return;
    _active = false;
    await _stopPlatformSession();
  }

  Future<void> _stopPlatformSession() async {
    try {
      await _nfc.stopSession();
    } catch (_) {
      return;
    }
  }

  @visibleForTesting
  static String? decodeMessage(NdefMessage? message) {
    if (message == null) return null;
    for (final record in message.records) {
      final text = decodeRecord(record);
      if (text != null && text.trim().isNotEmpty) return text.trim();
    }
    return null;
  }

  @visibleForTesting
  static String? decodeRecord(NdefRecord record) {
    final payload = record.payload;
    if (payload.isEmpty) return null;
    try {
      final isText =
          record.typeNameFormat == NdefTypeNameFormat.nfcWellknown &&
          record.type.length == 1 &&
          record.type.first == 0x54;
      if (isText) {
        final status = payload.first;
        final isUtf16 = (status & 0x80) != 0;
        final langCodeLength = status & 0x3F;
        final start = 1 + langCodeLength;
        if (start <= payload.length) {
          final body = payload.sublist(start);
          return isUtf16 ? _utf16(body) : _utf8(body);
        }
      }
      return _utf8(payload);
    } catch (_) {
      return null;
    }
  }

  static String _utf8(List<int> bytes) =>
      const Utf8Decoder(allowMalformed: true).convert(bytes);

  static String _utf16(List<int> bytes) {
    var littleEndian = false;
    var i = 0;
    if (bytes.length >= 2) {
      if (bytes[0] == 0xFF && bytes[1] == 0xFE) {
        littleEndian = true;
        i = 2;
      } else if (bytes[0] == 0xFE && bytes[1] == 0xFF) {
        i = 2;
      }
    }
    final units = <int>[];
    for (; i + 1 < bytes.length; i += 2) {
      units.add(
        littleEndian
            ? bytes[i] | (bytes[i + 1] << 8)
            : (bytes[i] << 8) | bytes[i + 1],
      );
    }
    return String.fromCharCodes(units);
  }
}
