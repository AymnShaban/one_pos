import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hashing;
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/crypto/crypto_key_manager.dart';
import 'package:one_pos/core/crypto/crypto_service.dart';
import 'package:one_pos/core/storage/secure/secure_storage.dart';

void main() {
  final crypto = CryptoService();
  final key = Uint8List.fromList(List.generate(32, (i) => i));
  final otherKey = Uint8List.fromList(List.generate(32, (i) => 255 - i));

  group('AES-256-GCM envelope', () {
    test('encrypt → decrypt round-trips (incl. unicode / empty)', () async {
      for (final text in ['', 'hello', 'كلمة سر ✓', 'x' * 5000]) {
        final env = await crypto.encryptString(text, key: key);
        expect(env, startsWith('${CryptoService.envelopePrefix}.1.'));
        expect(env.contains(text) && text.length > 3, isFalse);
        expect(await crypto.decryptString(env, key: key), text);
      }
    });

    test('wrong key fails authentication', () async {
      final env = await crypto.encryptString('secret', key: key);
      expect(
        () => crypto.decryptString(env, key: otherKey),
        throwsA(isA<CryptoAuthenticationException>()),
      );
    });

    test('any tampered byte (nonce, ciphertext or tag) is rejected', () async {
      final env = await crypto.encryptString('amount=100.00', key: key);
      final parts = env.split('.');
      final raw = base64Url.decode(parts[2]);
      for (final i in [0, 11, 12, raw.length - 17, raw.length - 1]) {
        final bad = Uint8List.fromList(raw)..[i] ^= 0x01;
        final tampered = '${parts[0]}.${parts[1]}.${base64Url.encode(bad)}';
        await expectLater(
          crypto.decryptString(tampered, key: key),
          throwsA(isA<CryptoAuthenticationException>()),
          reason: 'byte $i',
        );
      }
    });

    test('associated data is bound to the ciphertext', () async {
      final env = await crypto.encryptString(
        'v',
        key: key,
        associatedData: utf8.encode('slot-a'),
      );
      expect(
        await crypto.decryptString(
          env,
          key: key,
          associatedData: utf8.encode('slot-a'),
        ),
        'v',
      );
      expect(
        () => crypto.decryptString(
          env,
          key: key,
          associatedData: utf8.encode('slot-b'),
        ),
        throwsA(isA<CryptoAuthenticationException>()),
      );
    });

    test('every encryption uses a fresh nonce', () async {
      final nonces = <String>{};
      final envelopes = <String>{};
      for (var i = 0; i < 200; i++) {
        final env = await crypto.encryptString('same plaintext', key: key);
        envelopes.add(env);
        nonces.add(
          base64Encode(base64Url.decode(env.split('.')[2]).sublist(0, 12)),
        );
      }
      expect(nonces.length, 200);
      expect(envelopes.length, 200);
    });

    test('invalid payloads raise CryptoException, never return data', () async {
      for (final bad in [
        '',
        'plain text',
        'ogcm1.1',
        'ogcm2.1.AAAA',
        'ogcm1.x.AAAA',
        'ogcm1.0.AAAA',
        'ogcm1.1.!!!!',
        'ogcm1.1.${base64Url.encode(List.filled(10, 0))}',
      ]) {
        await expectLater(
          crypto.decryptString(bad, key: key),
          throwsA(isA<CryptoException>()),
          reason: bad,
        );
      }
    });

    test('rejects keys of the wrong size', () async {
      expect(
        () => crypto.encryptString('x', key: List.filled(16, 1)),
        throwsA(isA<CryptoException>()),
      );
    });

    test('generateKey is 32 random bytes', () {
      final a = crypto.generateKey();
      final b = crypto.generateKey();
      expect(a.length, 32);
      expect(a, isNot(equals(b)));
    });
  });

  group('legacy activation format compatibility', () {
    Future<String> serverPayload(String clear, String utf8Key) async {
      final algo = utf8Key.length == 16
          ? AesGcm.with128bits()
          : AesGcm.with256bits();
      final box = await algo.encrypt(
        utf8.encode(clear),
        secretKey: SecretKey(utf8.encode(utf8Key)),
      );
      return base64Encode([...box.nonce, ...box.mac.bytes, ...box.cipherText]);
    }

    test('decrypts the server layout with a 16-byte key (AES-128)', () async {
      const testKey = 'TEST-ONLY-KEY-16';
      final payload = await serverPayload('{"BaseURL":"x"}', testKey);
      expect(
        await crypto.decryptLegacyCombined(payload, key: utf8.encode(testKey)),
        '{"BaseURL":"x"}',
      );
    });

    test('tampered or wrong-key legacy payload is rejected', () async {
      const testKey = 'TEST-ONLY-KEY-16';
      final payload = await serverPayload('{"a":1}', testKey);
      expect(
        () => crypto.decryptLegacyCombined(
          payload,
          key: utf8.encode('OTHER-ONLY-KEY16'),
        ),
        throwsA(isA<CryptoAuthenticationException>()),
      );
      final raw = base64Decode(payload)..[30] ^= 1;
      expect(
        () => crypto.decryptLegacyCombined(
          base64Encode(raw),
          key: utf8.encode(testKey),
        ),
        throwsA(isA<CryptoAuthenticationException>()),
      );
      expect(
        () => crypto.decryptLegacyCombined('%%%', key: utf8.encode(testKey)),
        throwsA(isA<CryptoException>()),
      );
    });
  });

  group('HMAC / fingerprint / Ed25519', () {
    test('HMAC-SHA256 matches the reference implementation', () {
      final ref = base64Encode(
        hashing.Hmac(
          hashing.sha256,
          utf8.encode('k'),
        ).convert(utf8.encode('body123')).bytes,
      );
      expect(
        crypto.hmacSha256Base64(utf8.encode('k'), utf8.encode('body123')),
        ref,
      );
    });

    test(
      'fingerprint is stable, key-specific and does not contain the key',
      () {
        expect(crypto.fingerprint(key), crypto.fingerprint(key));
        expect(crypto.fingerprint(key), isNot(crypto.fingerprint(otherKey)));
        expect(
          crypto.fingerprint(key, domain: 'a'),
          isNot(crypto.fingerprint(key, domain: 'b')),
        );
        expect(crypto.fingerprint(key).contains(base64Encode(key)), isFalse);
      },
    );

    test(
      'Ed25519: valid signature passes, forged message / key fails',
      () async {
        final pair = await Ed25519().newKeyPair();
        final pub = (await pair.extractPublicKey()).bytes;
        final msg = utf8.encode('{"BaseURL":"https://tenant"}');
        final sig = (await Ed25519().sign(msg, keyPair: pair)).bytes;

        expect(
          await crypto.verifyEd25519(
            message: msg,
            signature: sig,
            publicKey: pub,
          ),
          isTrue,
        );
        expect(
          await crypto.verifyEd25519(
            message: utf8.encode('{"BaseURL":"https://evil"}'),
            signature: sig,
            publicKey: pub,
          ),
          isFalse,
        );
        final otherPub =
            (await (await Ed25519().newKeyPair()).extractPublicKey()).bytes;
        expect(
          await crypto.verifyEd25519(
            message: msg,
            signature: sig,
            publicKey: otherPub,
          ),
          isFalse,
        );
        expect(
          await crypto.verifyEd25519(
            message: msg,
            signature: [1, 2],
            publicKey: pub,
          ),
          isFalse,
        );
      },
    );
  });

  group('CryptoKeyManager', () {
    test('creates a key once, stores it only in secure storage', () async {
      final store = InMemorySecureStorage();
      final km = CryptoKeyManager(storage: store);
      final a = await km.currentKey('data');
      final b = await CryptoKeyManager(storage: store).currentKey('data');
      expect(a.version, 1);
      expect(b.key, a.key);
      expect(
        store.values.keys,
        everyElement(startsWith(SecureStorageKeys.cryptoKeyPrefix)),
      );
    });

    test('concurrent first use yields one key', () async {
      final store = InMemorySecureStorage();
      final km = CryptoKeyManager(storage: store);
      final keys = await Future.wait(
        List.generate(10, (_) => km.currentKey('k')),
      );
      expect(keys.map((k) => base64Encode(k.key)).toSet().length, 1);
    });

    test('rotation keeps old ciphertext readable and re-encrypts', () async {
      final km = CryptoKeyManager(storage: InMemorySecureStorage());
      final old = await km.encrypt('k', 'invoice-42');
      final rotated = await km.rotate('k');
      expect(rotated.version, 2);
      expect(await km.decrypt('k', old), 'invoice-42');

      final fresh = await km.reencrypt('k', old);
      expect(CryptoService().envelopeKeyVersion(fresh), 2);
      expect(await km.decrypt('k', fresh), 'invoice-42');
    });

    test('a secure-storage failure never creates a replacement key', () async {
      final store = InMemorySecureStorage();
      final km = CryptoKeyManager(storage: store);
      final original = await km.currentKey('k');
      store.failAll = true;
      await expectLater(
        CryptoKeyManager(storage: store).currentKey('k'),
        throwsA(isA<SecureStorageException>()),
      );
      store.failAll = false;
      expect(
        (await CryptoKeyManager(storage: store).currentKey('k')).key,
        original.key,
      );
    });

    test('missing key version cannot decrypt (no silent fallback)', () async {
      final store = InMemorySecureStorage();
      final km = CryptoKeyManager(storage: store);
      final env = await km.encrypt('k', 'x');
      store.values.removeWhere((k, _) => k.endsWith('.v1'));
      expect(() => km.decrypt('k', env), throwsA(isA<CryptoException>()));
    });
  });
}
