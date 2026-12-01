import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageException implements Exception {
  final String operation;
  final Object? cause;

  const SecureStorageException(this.operation, [this.cause]);

  @override
  String toString() => 'SecureStorageException($operation)';
}

abstract final class SecureStorageKeys {
  static const String hiveMasterKey = 'onepos.hive.master_key.v1';

  static const String cryptoKeyPrefix = 'onepos.crypto.key.';
}

abstract interface class SecureStorage {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);
}

class PlatformSecureStorage implements SecureStorage {
  PlatformSecureStorage([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: false),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
            mOptions: MacOsOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      throw SecureStorageException('read', e);
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e) {
      throw SecureStorageException('write', e);
    }
  }

  @override
  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e) {
      throw SecureStorageException('delete', e);
    }
  }
}

class InMemorySecureStorage implements SecureStorage {
  InMemorySecureStorage([Map<String, String>? initial])
    : values = {...?initial};

  final Map<String, String> values;

  bool failAll = false;

  void _check(String op) {
    if (failAll) throw SecureStorageException(op, 'simulated failure');
  }

  @override
  Future<String?> read(String key) async {
    _check('read');
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    _check('write');
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _check('delete');
    values.remove(key);
  }
}
