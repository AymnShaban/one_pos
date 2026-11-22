import 'dart:convert';

import 'package:nfc_manager/nfc_manager.dart';

/// Why an NFC read ended without a usable code.
enum NfcReadStatus { unavailable, unreadable, error }

/// Thin, UI-free wrapper around `nfc_manager` for reading an activation payload
/// from an NFC tag. Keeps all NFC session responsibilities out of the
/// activation screen's UI code.
///
/// Guards against multiple simultaneous sessions and always stops the session
/// (releasing the NFC adapter) after the first tag — success or failure.
///
/// Security: this only extracts the text stored on the tag. The tag UID is
/// never used as proof of activation; the extracted code is still validated by
/// the backend through the existing activation flow.
class NfcActivationReader {
  bool _active = false;

  bool get isScanning => _active;

  /// Whether this device has NFC available and enabled.
  Future<bool> isAvailable() async {
    try {
      return await NfcManager.instance.isAvailable();
    } catch (_) {
      return false;
    }
  }

  /// Starts a single-tag session.
  ///
  /// [onRead] receives the raw decoded tag text. [onError] receives the reason
  /// a read failed. The session auto-stops after the first tag. Call [stop] to
  /// cancel an in-progress session.
  Future<void> start({
    required void Function(String raw) onRead,
    required void Function(NfcReadStatus status) onError,
  }) async {
    if (_active) return; // prevent multiple simultaneous sessions
    _active = true;
    try {
      await NfcManager.instance.startSession(
        onDiscovered: (NfcTag tag) async {
          try {
            final text = _decodeTag(tag);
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
      );
    } catch (_) {
      _active = false;
      onError(NfcReadStatus.error);
    }
  }

  /// Stops the current session, if any, releasing the adapter.
  Future<void> stop() async {
    if (!_active) return;
    _active = false;
    try {
      await NfcManager.instance.stopSession();
    } catch (_) {
      // ignore: stopping an already-closed session is harmless
    }
  }

  String? _decodeTag(NfcTag tag) {
    final message = Ndef.from(tag)?.cachedMessage;
    if (message == null) return null;
    for (final record in message.records) {
      final text = _decodeRecord(record);
      if (text != null && text.trim().isNotEmpty) return text.trim();
    }
    return null;
  }

  /// Decodes an NDEF record: handles Well-Known Text ("T") records (status byte
  /// + language-code prefix) and falls back to a plain UTF-8 decode.
  String? _decodeRecord(NdefRecord record) {
    final payload = record.payload;
    if (payload.isEmpty) return null;
    try {
      final isText =
          record.typeNameFormat == NdefTypeNameFormat.nfcWellknown &&
              record.type.length == 1 &&
              record.type.first == 0x54; // 'T'
      if (isText) {
        final status = payload.first;
        final langCodeLength = status & 0x3F;
        final start = 1 + langCodeLength;
        if (start <= payload.length) {
          return _utf8(payload.sublist(start));
        }
      }
      return _utf8(payload);
    } catch (_) {
      return null;
    }
  }

  String _utf8(List<int> bytes) =>
      const Utf8Decoder(allowMalformed: true).convert(bytes);
}
