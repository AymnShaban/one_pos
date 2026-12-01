import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:one_pos/features/auth/data/datasources/nfc_activation_reader.dart';

NdefRecord _text(List<int> payload) => NdefRecord(
  typeNameFormat: NdefTypeNameFormat.nfcWellknown,
  type: Uint8List.fromList([0x54]),
  identifier: Uint8List(0),
  payload: Uint8List.fromList(payload),
);

List<int> _utf16be(String s) => [
  for (final u in s.codeUnits) ...[u >> 8, u & 0xFF],
];

void main() {
  const code = 'ABCD-EFGH-IJKL-MNOP';

  test('UTF-8 Text record (status bit 7 = 0)', () {
    final r = _text([0x02, ...ascii.encode('en'), ...utf8.encode(code)]);
    expect(NfcActivationReader.decodeRecord(r), code);
  });

  test('UTF-16 Text record without BOM is big-endian', () {
    final r = _text([0x82, ...ascii.encode('en'), ..._utf16be(code)]);
    expect(NfcActivationReader.decodeRecord(r), code);
  });

  test('UTF-16 Text record with a little-endian BOM', () {
    final le = [
      0xFF,
      0xFE,
      for (final u in code.codeUnits) ...[u & 0xFF, u >> 8],
    ];
    final r = _text([0x82, ...ascii.encode('ar'), ...le]);
    expect(NfcActivationReader.decodeRecord(r), code);
  });

  test('the package text factory round-trips', () {
    final msg = NdefMessage([NdefRecord.createText(code)]);
    expect(NfcActivationReader.decodeMessage(msg), code);
  });

  test('empty payload / no message is unreadable (null)', () {
    expect(NfcActivationReader.decodeMessage(null), isNull);
    expect(NfcActivationReader.decodeRecord(_text([])), isNull);
  });
}
