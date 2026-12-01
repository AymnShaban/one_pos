import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hashing;
import 'package:cryptography/cryptography.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/network/client/dio_factory.dart';
import 'package:one_pos/core/network/cryptography.dart';
import 'package:one_pos/features/auth/data/datasources/auth_data_source.dart';
import 'package:one_pos/features/auth/data/datasources/device_check_classifier.dart'
    show activationErrorKeyFor;

class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  final ResponseBody Function(RequestOptions o) respond;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

Future<String> _payload(String clear) async {
  final box = await AesGcm.with128bits().encrypt(
    utf8.encode(clear),
    secretKey: SecretKey(utf8.encode(aesGcmKey)),
  );
  return base64Encode([...box.nonce, ...box.mac.bytes, ...box.cipherText]);
}

AuthDataSourceImpl _source(_Adapter adapter) => AuthDataSourceImpl(
  dio: DioFactory.createActivationClient(
    adapter: adapter,
    enableLogging: false,
  ),
);

Future<Either> _getConfig(AuthDataSourceImpl s) => s.getDeviceConfig(
  key1: 'AAAA',
  key2: 'BBBB',
  key3: 'CCCC',
  key4: 'DDDD',
  deviceCode: 'dc',
  deviceWifiMAC: 'mac',
  deviceModel: 'm',
  deviceName: 'n',
);

Future<Either> _check(AuthDataSourceImpl s) => s.checkDeviceActivation(
  activationCode: 'AAAA-BBBB-CCCC-DDDD',
  deviceCode: 'dc',
  deviceWifiMAC: 'mac',
  deviceModel: 'm',
  deviceName: 'n',
);

void main() {
  group('activation contract', () {
    test('request carries the legacy signature headers', () async {
      final adapter = _Adapter(
        (_) => ResponseBody.fromString(
          '{"isSuccess":true,"value":true}',
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        ),
      );
      final result = await _check(_source(adapter));
      expect(result.isError, isFalse);

      final req = adapter.requests.single;
      final body = req.data as String;
      final ts = req.headers['X-Timestamp'] as String;
      final expected = base64Encode(
        hashing.Hmac(
          hashing.sha256,
          utf8.encode(hmacSecret),
        ).convert(utf8.encode(body + ts)).bytes,
      );
      expect(req.headers['X-Signature'], expected);
      expect(req.path, 'Device/CheckDeviceActivate');
      expect(req.baseUrl, contains('CustomerActivationAPI'));
    });

    test('encrypted config is decrypted and parsed', () async {
      final payload = await _payload(
        '[{"BaseURL":"https://tenant.example.invalid/api","DBDescription":"db"}]',
      );
      final adapter = _Adapter(
        (_) => ResponseBody.fromString('"$payload"', 200),
      );
      final result = await _getConfig(_source(adapter));
      expect(result.isError, isFalse);
      expect(result.getOrThrow().baseUrl, 'https://tenant.example.invalid/api');
    });

    test('a tampered config is rejected with the generic error', () async {
      final raw = base64Decode(await _payload('[{"BaseURL":"https://x"}]'));
      raw[raw.length - 1] ^= 1;
      final adapter = _Adapter(
        (_) => ResponseBody.fromString(base64Encode(raw), 200),
      );
      final result = await _getConfig(_source(adapter));
      expect(result.throwError().message, activationServerErrorKey);
    });
  });

  group('device check classification', () {
    ResponseBody json200(String body) => ResponseBody.fromString(
      body,
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );

    Future<String?> failureOf(_Adapter adapter) async {
      final result = await _check(_source(adapter));
      return result.fold((l) => l.message, (_) => null);
    }

    test('an active device passes', () async {
      final adapter = _Adapter(
        (_) => json200('{"isSuccess": true, "value": true}'),
      );
      expect(await failureOf(adapter), isNull);
    });

    test('an explicit inactive answer is a deactivation', () async {
      final adapter = _Adapter(
        (_) => json200('{"isSuccess": true, "value": false}'),
      );
      expect(await failureOf(adapter), deviceDeactivatedKey);
    });

    test('a wrapped server error does not wipe the activation', () async {
      final adapter = _Adapter(
        (_) => json200('{"isSuccess": false, "message": "db down"}'),
      );
      expect(await failureOf(adapter), activationServerErrorKey);
    });

    test('a non-JSON 200 body is a server error, not an exception', () async {
      final adapter = _Adapter(
        (_) => ResponseBody.fromString('<html>gateway</html>', 200),
      );
      expect(await failureOf(adapter), activationServerErrorKey);
    });

    test('a 400 validation error does not wipe the activation', () async {
      final adapter = _Adapter((_) => ResponseBody.fromString('{}', 400));
      expect(await failureOf(adapter), activationServerErrorKey);
    });

    test('403 and 410 remain deactivation signals', () async {
      expect(
        await failureOf(_Adapter((_) => ResponseBody.fromString('', 403))),
        deviceDeactivatedKey,
      );
      expect(
        await failureOf(_Adapter((_) => ResponseBody.fromString('', 410))),
        deviceDeactivatedKey,
      );
    });

    test('a 500 response is a server error', () async {
      final adapter = _Adapter((_) => ResponseBody.fromString('', 500));
      expect(await failureOf(adapter), activationServerErrorKey);
    });
  });

  group('activation backend error envelope', () {
    const alreadyActivated =
        '{"value": null, "isSuccess": false, "error": "Device already activated"}';

    Future<String?> configFailure(_Adapter adapter) async {
      final result = await _getConfig(_source(adapter));
      return result.fold((l) => l.message, (_) => null);
    }

    test('"Device already activated" (200) maps to its friendly key', () async {
      final adapter = _Adapter(
        (_) => ResponseBody.fromString(alreadyActivated, 200),
      );
      expect(await configFailure(adapter), deviceAlreadyActivatedKey);

      // The request itself is unchanged: same endpoint, same signed body.
      final req = adapter.requests.single;
      expect(req.path, 'Device/GetDeviceConfig');
      final body = json.decode(req.data as String) as Map;
      expect(body['activationCode'], 'AAAA-BBBB-CCCC-DDDD');
      expect(body['deviceCode'], 'dc');
      expect(req.headers['X-Signature'], isNotNull);
    });

    test('"Device already activated" (400) maps to its friendly key', () async {
      final adapter = _Adapter(
        (_) => ResponseBody.fromString(alreadyActivated, 400),
      );
      expect(await configFailure(adapter), deviceAlreadyActivatedKey);
    });

    test('matching ignores case, spacing and trailing punctuation', () {
      expect(
        activationErrorKeyFor('  device ALREADY activated. '),
        deviceAlreadyActivatedKey,
      );
    });

    test('an unknown backend error uses the safe fallback key', () async {
      final adapter = _Adapter(
        (_) => ResponseBody.fromString(
          '{"isSuccess": false, "error": "SqlException at line 42"}',
          400,
        ),
      );
      expect(await configFailure(adapter), activationRejectedKey);
    });

    test('a non-envelope failure keeps the server-error key', () async {
      final adapter = _Adapter((_) => ResponseBody.fromString('', 500));
      expect(await configFailure(adapter), activationServerErrorKey);
    });

    test('no configuration returns a translatable key', () async {
      final adapter = _Adapter((_) => ResponseBody.fromString('', 200));
      expect(await configFailure(adapter), noConfigurationFoundKey);
    });
  });
}
