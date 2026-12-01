import 'dart:convert';
import 'dart:typed_data';

import 'package:hive_flutter/hive_flutter.dart';

import '../../crypto/crypto_service.dart';
import '../../logging/safe_log.dart';
import '../secure/secure_storage.dart';
import 'hive_box_copy.dart';

export 'hive_box_copy.dart';

class HiveEncryption {
  HiveEncryption({required SecureStorage secureStorage, CryptoService? crypto})
    : _secure = secureStorage,
      _crypto = crypto ?? CryptoService();

  final SecureStorage _secure;
  final CryptoService _crypto;

  static const String metaBoxName = 'onepos_storage_meta';
  static const String _fingerprintKey = 'key.fingerprint';
  static const String _formatKey = 'format.version';
  static const int formatVersion = 1;

  static const String stateMigrated = 'migrated';
  static const String stateRetired = 'retired';

  Box<dynamic>? _meta;
  HiveAesCipher? _cipher;
  bool _prepared = false;

  final List<String> keyLossAffected = [];

  bool get isEncryptionAvailable => _cipher != null;

  String _stateKey(String box) => 'state.$box';
  String _genKey(String box) => 'gen.$box';

  String? stateOf(String box) => _meta?.get(_stateKey(box)) as String?;

  String encryptedNameOf(String box) {
    final gen = (_meta?.get(_genKey(box)) as int?) ?? 0;
    return gen == 0 ? '${box}__enc' : '${box}__enc$gen';
  }

  Future<void> prepare() async {
    if (_prepared) return;
    _prepared = true;
    try {
      _meta = await Hive.openBox<dynamic>(metaBoxName);
    } catch (e) {
      _log(
        'meta box could not be opened (${e.runtimeType}); encrypted '
        'boxes run in memory this session',
      );
      return;
    }

    final String? stored;
    try {
      stored = await _secure.read(SecureStorageKeys.hiveMasterKey);
    } catch (e) {
      _log('master key unavailable (${e.runtimeType}); nothing modified');
      return;
    }

    final knownFingerprint = _meta!.get(_fingerprintKey) as String?;
    Uint8List key;
    if (stored == null) {
      key = _crypto.generateKey();
      try {
        await _secure.write(SecureStorageKeys.hiveMasterKey, base64Encode(key));
        final check = await _secure.read(SecureStorageKeys.hiveMasterKey);
        if (check != base64Encode(key)) {
          _log('master key could not be persisted; nothing modified');
          return;
        }
      } catch (e) {
        _log('master key could not be stored (${e.runtimeType})');
        return;
      }
    } else {
      try {
        key = base64Decode(stored);
      } on FormatException {
        _log('stored master key is malformed; nothing modified');
        return;
      }
      if (key.length != CryptoService.keyLength) {
        _log('stored master key has a bad length; nothing modified');
        return;
      }
    }

    final fingerprint = _crypto.fingerprint(key, domain: 'onepos.hive.v1');
    if (knownFingerprint != null && knownFingerprint != fingerprint) {
      await _startNewGenerations();
    }
    await _meta!.put(_fingerprintKey, fingerprint);
    await _meta!.put(_formatKey, formatVersion);
    await _meta!.flush();
    _cipher = HiveAesCipher(key);
  }

  Future<void> _startNewGenerations() async {
    final boxes = _meta!.keys
        .whereType<String>()
        .where((k) => k.startsWith('state.'))
        .map((k) => k.substring('state.'.length))
        .toList();
    for (final box in boxes) {
      final gen = (_meta!.get(_genKey(box)) as int?) ?? 0;
      await _meta!.put(_genKey(box), gen + 1);
      if (stateOf(box) == stateRetired) keyLossAffected.add(box);
      await _meta!.delete(_stateKey(box));
    }
    _log(
      'master key differs from the one the encrypted boxes were written '
      'with (${boxes.length} boxes); old files kept, new generation started',
    );
  }

  Future<OpenedBox<T>> open<T>(
    String name, {
    required Future<Box<T>> Function() openLegacy,
  }) async {
    final state = stateOf(name);
    final cipher = _cipher;

    if (cipher == null) {
      if (_meta != null && state == null) {
        return OpenedBox(await openLegacy());
      }
      return OpenedBox(await _inMemory<T>(name), inMemoryFallback: true);
    }

    if (state == null) return _migrate<T>(name, cipher, openLegacy);

    final box = await Hive.openBox<T>(
      encryptedNameOf(name),
      encryptionCipher: cipher,
    );
    if (state == stateMigrated) await _retireLegacy(name);
    return OpenedBox(box);
  }

  Future<OpenedBox<T>> _migrate<T>(
    String name,
    HiveAesCipher cipher,
    Future<Box<T>> Function() openLegacy,
  ) async {
    while (await Hive.boxExists(encryptedNameOf(name))) {
      final gen = (_meta!.get(_genKey(name)) as int?) ?? 0;
      await _meta!.put(_genKey(name), gen + 1);
    }

    Map<dynamic, T> entries = {};
    Box<T>? legacy;
    if (await Hive.boxExists(name)) {
      try {
        legacy = await openLegacy();
      } catch (e) {
        _log(
          'legacy box "$name" could not be opened (${e.runtimeType}); '
          'migration postponed, file kept',
        );
        return OpenedBox(await _inMemory<T>(name), inMemoryFallback: true);
      }
      if (legacy.path == null) {
        return OpenedBox(legacy, inMemoryFallback: true);
      }
      entries = Map<dynamic, T>.of(legacy.toMap());
    }

    final encName = encryptedNameOf(name);
    var enc = await Hive.openBox<T>(encName, encryptionCipher: cipher);
    await enc.putAll(entries);
    await enc.flush();
    await enc.close();
    enc = await Hive.openBox<T>(encName, encryptionCipher: cipher);
    final problem = verifyCopy(entries, enc.toMap());
    if (problem != null) {
      _log(
        'migration of "$name" failed verification ($problem); plaintext '
        'box kept and used',
      );
      await enc.close();
      return OpenedBox(legacy ?? await openLegacy());
    }

    await _meta!.put(_stateKey(name), stateMigrated);
    await _meta!.flush();
    await legacy?.close();
    _log(
      'box "$name" migrated to encrypted storage (${entries.length} '
      'entries)',
    );
    return OpenedBox(enc);
  }

  Future<void> _retireLegacy(String name) async {
    try {
      if (await Hive.boxExists(name)) {
        final legacy = Hive.isBoxOpen(name)
            ? Hive.box<dynamic>(name)
            : await Hive.openBox<dynamic>(name);
        await legacy.clear();
        await legacy.compact();
        await legacy.close();
      }
      await _meta!.put(_stateKey(name), stateRetired);
      await _meta!.flush();
    } catch (e) {
      _log('plaintext copy of "$name" not retired yet (${e.runtimeType})');
    }
  }

  Future<Box<T>> _inMemory<T>(String name) async {
    _log('box "$name" runs in memory this session; files untouched');
    return Hive.openBox<T>('${name}__mem', bytes: Uint8List(0));
  }

  static String? verifyCopy(Map<dynamic, dynamic> original, Map copy) =>
      verifyHiveBoxCopy(original, copy);

  static void _log(String message) => SafeLog.info('HiveEncryption', message);
}
