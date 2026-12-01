import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import '../storage/secure/secure_storage.dart';
import 'crypto_service.dart';

class CryptoKeyManager {
  CryptoKeyManager({required SecureStorage storage, CryptoService? crypto})
    : _storage = storage,
      _crypto = crypto ?? CryptoService();

  final SecureStorage _storage;
  final CryptoService _crypto;

  final Map<String, Future<({int version, Uint8List key})>> _inFlight = {};

  String _versionKey(String keyId, int v) =>
      '${SecureStorageKeys.cryptoKeyPrefix}$keyId.v$v';
  String _currentKey(String keyId) =>
      '${SecureStorageKeys.cryptoKeyPrefix}$keyId.current';

  Future<({int version, Uint8List key})> currentKey(String keyId) {
    return _inFlight[keyId] ??= _loadOrCreate(keyId).whenComplete(() {
      _inFlight.remove(keyId);
    });
  }

  Future<({int version, Uint8List key})> _loadOrCreate(String keyId) async {
    final current = int.tryParse(await _storage.read(_currentKey(keyId)) ?? '');
    if (current != null) {
      final key = await keyForVersion(keyId, current);
      if (key != null) return (version: current, key: key);
      throw CryptoException('active key version $current of "$keyId" missing');
    }
    return _install(keyId, 1);
  }

  Future<Uint8List?> keyForVersion(String keyId, int version) async {
    final raw = await _storage.read(_versionKey(keyId, version));
    if (raw == null) return null;
    final bytes = base64Decode(raw);
    if (bytes.length != CryptoService.keyLength) {
      throw CryptoException('stored key "$keyId" v$version has a bad length');
    }
    return bytes;
  }

  Future<({int version, Uint8List key})> rotate(String keyId) async {
    final current = int.tryParse(await _storage.read(_currentKey(keyId)) ?? '');
    return _install(keyId, (current ?? 0) + 1);
  }

  Future<({int version, Uint8List key})> _install(String keyId, int v) async {
    final key = _crypto.generateKey();
    await _storage.write(_versionKey(keyId, v), base64Encode(key));
    await _storage.write(_currentKey(keyId), '$v');
    return (version: v, key: key);
  }

  Future<String> encrypt(
    String keyId,
    String plaintext, {
    List<int> associatedData = const [],
  }) async {
    final k = await currentKey(keyId);
    return _crypto.encryptString(
      plaintext,
      key: k.key,
      keyVersion: k.version,
      associatedData: associatedData,
    );
  }

  Future<String> decrypt(
    String keyId,
    String envelope, {
    List<int> associatedData = const [],
  }) async {
    final version = _crypto.envelopeKeyVersion(envelope);
    final key = await keyForVersion(keyId, version);
    if (key == null) {
      throw CryptoException('key "$keyId" v$version is not available');
    }
    return _crypto.decryptString(
      envelope,
      key: key,
      associatedData: associatedData,
    );
  }

  Future<String> reencrypt(
    String keyId,
    String envelope, {
    List<int> associatedData = const [],
  }) async {
    final clear = await decrypt(
      keyId,
      envelope,
      associatedData: associatedData,
    );
    final fresh = await encrypt(keyId, clear, associatedData: associatedData);
    final check = await decrypt(keyId, fresh, associatedData: associatedData);
    if (check != clear) {
      throw const CryptoException('re-encryption verification failed');
    }
    return fresh;
  }
}
