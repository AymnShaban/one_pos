import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hashing;
import 'package:cryptography/cryptography.dart';

class CryptoException implements Exception {
  final String message;

  const CryptoException(this.message);

  @override
  String toString() => 'CryptoException: $message';
}

class CryptoAuthenticationException extends CryptoException {
  const CryptoAuthenticationException()
    : super('ciphertext failed authentication (wrong key or tampered data)');
}

class CryptoService {
  CryptoService({Random? random}) : _random = random ?? Random.secure();

  final Random _random;
  static final AesGcm _aes256 = AesGcm.with256bits();

  static const int keyLength = 32;
  static const int nonceLength = 12;
  static const int macLength = 16;

  static const String envelopePrefix = 'ogcm1';

  Uint8List generateKey([int length = keyLength]) {
    final out = Uint8List(length);
    for (var i = 0; i < length; i++) {
      out[i] = _random.nextInt(256);
    }
    return out;
  }

  Future<String> encryptString(
    String plaintext, {
    required List<int> key,
    int keyVersion = 1,
    List<int> associatedData = const [],
  }) async {
    final box = await encryptBytes(
      utf8.encode(plaintext),
      key: key,
      associatedData: associatedData,
    );
    return '$envelopePrefix.$keyVersion.${base64Url.encode(box)}';
  }

  int envelopeKeyVersion(String envelope) => _parseEnvelope(envelope).$1;

  Future<String> decryptString(
    String envelope, {
    required List<int> key,
    List<int> associatedData = const [],
  }) async {
    final (_, combined) = _parseEnvelope(envelope);
    final clear = await decryptBytes(
      combined,
      key: key,
      associatedData: associatedData,
    );
    try {
      return utf8.decode(clear);
    } on FormatException {
      throw const CryptoException('decrypted payload is not valid UTF-8');
    }
  }

  Future<Uint8List> encryptBytes(
    List<int> clear, {
    required List<int> key,
    List<int> associatedData = const [],
  }) async {
    _checkKey(key, keyLength);
    final nonce = generateKey(nonceLength);
    final box = await _aes256.encrypt(
      clear,
      secretKey: SecretKeyData(key),
      nonce: nonce,
      aad: associatedData,
    );
    return Uint8List.fromList([...nonce, ...box.cipherText, ...box.mac.bytes]);
  }

  Future<Uint8List> decryptBytes(
    List<int> combined, {
    required List<int> key,
    List<int> associatedData = const [],
  }) async {
    _checkKey(key, keyLength);
    if (combined.length < nonceLength + macLength) {
      throw const CryptoException('ciphertext is too short');
    }
    final box = SecretBox(
      combined.sublist(nonceLength, combined.length - macLength),
      nonce: combined.sublist(0, nonceLength),
      mac: Mac(combined.sublist(combined.length - macLength)),
    );
    return _open(_aes256, box, key, associatedData);
  }

  Future<String> decryptLegacyCombined(
    String base64Data, {
    required List<int> key,
  }) async {
    final Uint8List data;
    try {
      data = base64Decode(base64Data.trim());
    } on FormatException {
      throw const CryptoException('payload is not valid base64');
    }
    if (data.length < nonceLength + macLength) {
      throw const CryptoException('payload is too short');
    }
    final AesGcm algorithm = switch (key.length) {
      16 => AesGcm.with128bits(),
      32 => AesGcm.with256bits(),
      _ => throw const CryptoException('legacy key must be 16 or 32 bytes'),
    };
    final box = SecretBox(
      data.sublist(nonceLength + macLength),
      nonce: data.sublist(0, nonceLength),
      mac: Mac(data.sublist(nonceLength, nonceLength + macLength)),
    );
    final clear = await _open(algorithm, box, key, const []);
    try {
      return utf8.decode(clear);
    } on FormatException {
      throw const CryptoException('decrypted payload is not valid UTF-8');
    }
  }

  String hmacSha256Base64(List<int> key, List<int> message) {
    final digest = hashing.Hmac(hashing.sha256, key).convert(message);
    return base64Encode(digest.bytes);
  }

  String fingerprint(List<int> key, {String domain = 'onepos.key-check.v1'}) {
    return hashing.sha256.convert([
      ...utf8.encode(domain),
      0,
      ...key,
    ]).toString();
  }

  Future<bool> verifyEd25519({
    required List<int> message,
    required List<int> signature,
    required List<int> publicKey,
  }) async {
    if (signature.length != 64 || publicKey.length != 32) return false;
    try {
      return await Ed25519().verify(
        message,
        signature: Signature(
          signature,
          publicKey: SimplePublicKey(publicKey, type: KeyPairType.ed25519),
        ),
      );
    } catch (_) {
      return false;
    }
  }

  Future<Uint8List> _open(
    AesGcm algorithm,
    SecretBox box,
    List<int> key,
    List<int> aad,
  ) async {
    try {
      final clear = await algorithm.decrypt(
        box,
        secretKey: SecretKeyData(key),
        aad: aad,
      );
      return Uint8List.fromList(clear);
    } on SecretBoxAuthenticationError {
      throw const CryptoAuthenticationException();
    } catch (e) {
      if (e is CryptoException) rethrow;
      throw const CryptoException('decryption failed');
    }
  }

  (int, Uint8List) _parseEnvelope(String envelope) {
    final parts = envelope.split('.');
    if (parts.length != 3 || parts[0] != envelopePrefix) {
      throw const CryptoException('unrecognised envelope format');
    }
    final version = int.tryParse(parts[1]);
    if (version == null || version < 1) {
      throw const CryptoException('invalid key version in envelope');
    }
    try {
      return (version, base64Url.decode(parts[2]));
    } on FormatException {
      throw const CryptoException('envelope payload is not valid base64');
    }
  }

  static void _checkKey(List<int> key, int length) {
    if (key.length != length) {
      throw CryptoException('key must be $length bytes');
    }
  }
}
