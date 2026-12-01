import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:one_pos/features/auth/data/datasources/nfc_activation_reader.dart';

class _FakeNfc implements NfcManager {
  int starts = 0;
  int stops = 0;
  NfcTagCallback? onDiscovered;
  NfcErrorCallback? onError;

  Completer<void>? startGate;
  Object? startError;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<void> startSession({
    required NfcTagCallback onDiscovered,
    Set<NfcPollingOption>? pollingOptions,
    String? alertMessage,
    bool? invalidateAfterFirstRead = true,
    NfcErrorCallback? onError,
  }) async {
    starts++;
    this.onDiscovered = onDiscovered;
    this.onError = onError;
    if (startError != null) throw startError!;
    if (startGate != null) await startGate!.future;
  }

  @override
  Future<void> stopSession({String? alertMessage, String? errorMessage}) async {
    stops++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

NfcTag _textTag(String text) {
  final lang = utf8.encode('en');
  final payload = Uint8List.fromList([
    lang.length,
    ...lang,
    ...utf8.encode(text),
  ]);
  return NfcTag(
    handle: 'h',
    data: {
      'ndef': {
        'identifier': Uint8List(0),
        'isWritable': false,
        'maxSize': 0,
        'canMakeReadOnly': false,
        'cachedMessage': {
          'records': [
            {
              'typeNameFormat': 1,
              'type': Uint8List.fromList([0x54]),
              'identifier': Uint8List(0),
              'payload': payload,
            },
          ],
        },
      },
    },
  );
}

void main() {
  late _FakeNfc nfc;
  late NfcActivationReader reader;
  late List<String> reads;
  late List<NfcReadStatus> errors;

  setUp(() {
    nfc = _FakeNfc();
    reader = NfcActivationReader(manager: nfc);
    reads = [];
    errors = [];
  });

  Future<void> start() => reader.start(onRead: reads.add, onError: errors.add);

  test(
    'one session at a time: a second start while scanning is ignored',
    () async {
      await start();
      await start();
      expect(nfc.starts, 1);
      expect(reader.isScanning, isTrue);
    },
  );

  test('a text tag is read once, then the session stops', () async {
    await start();
    await nfc.onDiscovered!(_textTag('ABCD-EFGH-IJKL-MNOP'));
    expect(reads, ['ABCD-EFGH-IJKL-MNOP']);
    expect(errors, isEmpty);
    expect(nfc.stops, 1);
    expect(reader.isScanning, isFalse);
  });

  test(
    'an unreadable tag reports "unreadable" and stops the session',
    () async {
      await start();
      await nfc.onDiscovered!(const NfcTag(handle: 'h', data: {}));
      expect(errors, [NfcReadStatus.unreadable]);
      expect(nfc.stops, 1);
      expect(reader.isScanning, isFalse);
    },
  );

  test('closed while startSession is still pending → the late session is '
      'stopped, never left open', () async {
    nfc.startGate = Completer<void>();
    final starting = start();
    await reader.stop();
    nfc.startGate!.complete();
    await starting;
    expect(nfc.stops, greaterThanOrEqualTo(1));
    expect(reader.isScanning, isFalse);
  });

  test('a tag discovered after cancel is ignored', () async {
    await start();
    final callback = nfc.onDiscovered!;
    await reader.stop();
    await callback(_textTag('ABCD-EFGH-IJKL-MNOP'));
    expect(reads, isEmpty);
    expect(errors, isEmpty);
  });

  test('iOS session error ends the session and allows a new one', () async {
    await start();
    await nfc.onError!(
      const NfcError(type: NfcErrorType.sessionTimeout, message: 'timeout'),
    );
    expect(errors, [NfcReadStatus.error]);
    expect(reader.isScanning, isFalse);
    await start();
    expect(nfc.starts, 2, reason: 'not stuck in "scanning"');
  });

  test(
    'a failing startSession reports an error and is not left active',
    () async {
      nfc.startError = Exception('NFC disabled');
      await start();
      expect(errors, [NfcReadStatus.error]);
      expect(reader.isScanning, isFalse);
    },
  );
}
