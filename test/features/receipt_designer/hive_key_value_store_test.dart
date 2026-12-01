import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';

void main() {
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('rd_box');
    Hive.init(tmp.path);
  });
  tearDown(() async {
    await Hive.close();
    try {
      await tmp.delete(recursive: true);
    } catch (_) {}
  });

  test('a write before open() fails loudly instead of a silent no-op', () {
    final kv = HiveKeyValueStore();
    expect(() => kv.write('k', 'v'), throwsStateError);
    expect(() => kv.delete('k'), throwsStateError);
  });

  test('saved designs persist across a reopen', () async {
    final kv = HiveKeyValueStore();
    await kv.open();
    expect(kv.isPersistent, isTrue);
    await kv.write('rt_A_active', '{"v":1}');
    await Hive.close();

    Hive.init(tmp.path);
    final again = HiveKeyValueStore();
    await again.open();
    expect(again.read('rt_A_active'), '{"v":1}');
  });

  test('an unopenable box keeps its file and falls back to memory', () async {
    final other = await Hive.openBox<int>(HiveKeyValueStore.boxName);
    await other.put('x', 1);
    final kv = HiveKeyValueStore();
    await kv.open();
    expect(kv.isPersistent, isFalse);
    await kv.write('k', 'v');
    expect(kv.read('k'), 'v');
    expect(
      File('${tmp.path}/${HiveKeyValueStore.boxName}.hive').existsSync(),
      isTrue,
    );
    expect(other.get('x'), 1, reason: 'existing data untouched');
  });
}
