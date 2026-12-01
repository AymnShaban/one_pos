import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/core/storage/hive/hive_encryption.dart';
import 'package:one_pos/core/storage/hive/hive_service_impl.dart';
import 'package:one_pos/core/storage/secure/secure_storage.dart';

const _jwt = 'eyJhbGciOiJIUzI1NiJ9.SECRET-JWT-PAYLOAD.sig';
const _dbPassword = 'DB-PASSWORD-123456';

bool _fileContains(File f, String needle) {
  if (!f.existsSync()) return false;
  final bytes = f.readAsBytesSync();
  final n = needle.codeUnits;
  outer:
  for (var i = 0; i + n.length <= bytes.length; i++) {
    for (var j = 0; j < n.length; j++) {
      if (bytes[i + j] != n[j]) continue outer;
    }
    return true;
  }
  return false;
}

Future<void> _writeLegacyData(String path) async {
  Hive.init(path);
  if (!Hive.isAdapterRegistered(ItemModelAdapter().typeId)) {
    Hive.registerAdapter(ItemModelAdapter());
  }
  final settings = await Hive.openBox('settings_box');
  await settings.put('jwt_token', _jwt);
  await settings.put('activation_code', 'ABCD-EFGH-IJKL-MNOP');
  await settings.put('app_config', {
    'BaseURL': 'http://example.invalid/',
    'PassWord': _dbPassword,
  });
  final basket = await Hive.openBox<ItemModel>('basket_box');
  await basket.add(
    const ItemModel.empty().copyWith(
      productId: 7,
      barCode: 'B-7',
      price: 12.5,
      salesQuantity: 3,
    ),
  );
  await Hive.close();
}

void main() {
  late Directory tmp;
  late InMemorySecureStorage keys;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('hive_enc');
    keys = InMemorySecureStorage();
  });

  tearDown(() async {
    await Hive.close();
    try {
      await tmp.delete(recursive: true);
    } catch (_) {}
  });

  File box(String name) => File('${tmp.path}/$name.hive');
  final hive = HiveServiceImpl.instance;

  test('first launch migrates plaintext data, keeps a plaintext safety copy, '
      'and the encrypted file holds no secret in clear', () async {
    await _writeLegacyData(tmp.path);
    expect(_fileContains(box('settings_box'), _jwt), isTrue);

    await HiveServiceImpl.initAt(tmp.path, secureStorage: keys);

    expect(hive.getJwtToken(), _jwt);
    expect(hive.getActivationCode(), 'ABCD-EFGH-IJKL-MNOP');
    expect(hive.getServerPassword(), _dbPassword);
    final basket = await hive.getBasketItems();
    expect(basket.single.productId, 7);
    expect(basket.single.salesQuantity, 3);
    expect(HiveServiceImpl.openFailures, isEmpty);

    expect(box('settings_box__enc').existsSync(), isTrue);
    expect(_fileContains(box('settings_box__enc'), _jwt), isFalse);
    expect(_fileContains(box('settings_box__enc'), _dbPassword), isFalse);
    expect(_fileContains(box('settings_box'), _jwt), isTrue);
    expect(keys.values.keys, contains(SecureStorageKeys.hiveMasterKey));
  });

  test('second launch retires the plaintext copy; data still intact', () async {
    await _writeLegacyData(tmp.path);
    await HiveServiceImpl.initAt(tmp.path, secureStorage: keys);
    await Hive.close();

    await HiveServiceImpl.initAt(tmp.path, secureStorage: keys);
    expect(hive.getJwtToken(), _jwt);
    expect((await hive.getBasketItems()).single.price, 12.5);
    expect(
      HiveServiceImpl.encryption!.stateOf('settings_box'),
      HiveEncryption.stateRetired,
    );
    expect(box('settings_box').existsSync(), isTrue);
    expect(_fileContains(box('settings_box'), _jwt), isFalse);
    expect(_fileContains(box('settings_box'), _dbPassword), isFalse);
  });

  test('new writes after migration are encrypted at rest', () async {
    await HiveServiceImpl.initAt(tmp.path, secureStorage: keys);
    await hive.saveJwtToken('NEW-TOKEN-ABCDEFGHIJKLMNOP');
    await Hive.close();
    expect(
      _fileContains(box('settings_box__enc'), 'NEW-TOKEN-ABCDEFGHIJKLMNOP'),
      isFalse,
    );
    expect(
      _fileContains(box('settings_box'), 'NEW-TOKEN-ABCDEFGHIJKLMNOP'),
      isFalse,
    );

    await HiveServiceImpl.initAt(tmp.path, secureStorage: keys);
    expect(hive.getJwtToken(), 'NEW-TOKEN-ABCDEFGHIJKLMNOP');
  });

  test('secure storage unavailable before migration: legacy data used as '
      'before and nothing is modified', () async {
    await _writeLegacyData(tmp.path);
    final before = box('settings_box').readAsBytesSync();
    keys.failAll = true;

    await HiveServiceImpl.initAt(tmp.path, secureStorage: keys);
    expect(hive.getJwtToken(), _jwt);
    expect(HiveServiceImpl.encryption!.isEncryptionAvailable, isFalse);
    expect(box('settings_box__enc').existsSync(), isFalse);
    await Hive.close();
    expect(box('settings_box').readAsBytesSync(), before);
  });

  test('secure storage unavailable after migration: encrypted file untouched, '
      'data comes back when the store recovers', () async {
    await _writeLegacyData(tmp.path);
    await HiveServiceImpl.initAt(tmp.path, secureStorage: keys);
    await Hive.close();
    await HiveServiceImpl.initAt(tmp.path, secureStorage: keys);
    await Hive.close();
    final encBefore = box('settings_box__enc').readAsBytesSync();

    keys.failAll = true;
    await HiveServiceImpl.initAt(tmp.path, secureStorage: keys);
    expect(hive.getJwtToken(), isNull);
    expect(HiveServiceImpl.openFailures, contains('settings_box'));
    await Hive.close();
    expect(box('settings_box__enc').readAsBytesSync(), encBefore);

    keys.failAll = false;
    await HiveServiceImpl.initAt(tmp.path, secureStorage: keys);
    expect(hive.getJwtToken(), _jwt);
  });

  test('a replaced key never truncates the old encrypted file', () async {
    await _writeLegacyData(tmp.path);
    await HiveServiceImpl.initAt(tmp.path, secureStorage: keys);
    await Hive.close();
    await HiveServiceImpl.initAt(tmp.path, secureStorage: keys);
    await Hive.close();
    final encBefore = box('settings_box__enc').readAsBytesSync();

    final otherDevice = InMemorySecureStorage();
    await HiveServiceImpl.initAt(tmp.path, secureStorage: otherDevice);
    expect(hive.getJwtToken(), isNull);
    expect(
      HiveServiceImpl.encryption!.keyLossAffected,
      contains('settings_box'),
    );
    await hive.saveJwtToken('AFTER-RESTORE');
    await Hive.close();
    expect(
      Uint8List.fromList(box('settings_box__enc').readAsBytesSync()),
      encBefore,
    );

    await HiveServiceImpl.initAt(tmp.path, secureStorage: otherDevice);
    expect(hive.getJwtToken(), 'AFTER-RESTORE');
  });

  test('verifyCopy detects a lossy copy', () {
    expect(
      HiveEncryption.verifyCopy(
        {
          'a': 1,
          'b': [1, 2],
        },
        {
          'a': 1,
          'b': [1, 2],
        },
      ),
      isNull,
    );
    expect(HiveEncryption.verifyCopy({'a': 1}, {}), isNotNull);
    expect(HiveEncryption.verifyCopy({'a': 1}, {'a': 2}), isNotNull);
    expect(
      HiveEncryption.verifyCopy(
        {
          'a': {'x': 'y'},
        },
        {
          'a': {'x': 'z'},
        },
      ),
      isNotNull,
    );
  });
}
