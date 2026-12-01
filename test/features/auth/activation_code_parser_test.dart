import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/auth/presentation/manager/activation_code_parser.dart';

void main() {
  group('parseActivationCode', () {
    test('normalizes a plain 16-char code into four dashed groups', () {
      expect(parseActivationCode('72839D98F38D43SA'), '7283-9D98-F38D-43SA');
    });

    test('accepts an already-dashed code', () {
      expect(parseActivationCode('7283-9D98-F38D-43SA'), '7283-9D98-F38D-43SA');
    });

    test('lower-cases and trims surrounding noise', () {
      expect(
        parseActivationCode('  7283-9d98-f38d-43sa  '),
        '7283-9D98-F38D-43SA',
      );
    });

    test('strips arbitrary separators from untrusted payloads', () {
      expect(parseActivationCode('7283 9D98 F38D 43SA'), '7283-9D98-F38D-43SA');
      expect(parseActivationCode('7283.9D98/F38D:43SA'), '7283-9D98-F38D-43SA');
    });

    test('rejects codes that are too short', () {
      expect(parseActivationCode('7283-9D98'), isNull);
    });

    test('rejects codes that are too long', () {
      expect(parseActivationCode('72839D98F38D43SAEXTRA'), isNull);
    });

    test('rejects empty / junk input', () {
      expect(parseActivationCode(''), isNull);
      expect(parseActivationCode('----'), isNull);
      expect(parseActivationCode('not a code'), isNull);
    });
  });
}
