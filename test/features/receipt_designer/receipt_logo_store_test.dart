import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/receipt_designer/data/models/company_receipt_config.dart';
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_logo_store.dart';
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';

void main() {
  late Directory tmp;
  setUp(() async => tmp = await Directory.systemTemp.createTemp('logo'));
  tearDown(() async {
    try {
      await tmp.delete(recursive: true);
    } catch (_) {}
  });

  test('stored copy survives the picker cache being cleared', () async {
    final cache = await Directory('${tmp.path}/cache').create();
    final picked = File('${cache.path}/image_picker123.jpg')
      ..writeAsBytesSync([1, 2, 3, 4]);
    final store = ReceiptLogoStore(
      baseDirectory: () async => Directory('${tmp.path}/support'),
    );

    final path = await store.store(picked);
    await cache.delete(recursive: true);

    expect(path, startsWith('${tmp.path}/support/${ReceiptLogoStore.folder}'));
    expect(path, endsWith('.jpg'));
    expect(File(path).readAsBytesSync(), [1, 2, 3, 4]);
  });

  test('keeps only the most recent copies', () async {
    final src = File('${tmp.path}/a.png')..writeAsBytesSync([9]);
    final store = ReceiptLogoStore(
      baseDirectory: () async => Directory('${tmp.path}/support'),
    );
    final paths = <String>[];
    for (var i = 0; i < ReceiptLogoStore.keep + 3; i++) {
      paths.add(await store.store(src));
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    final left = Directory(
      '${tmp.path}/support/${ReceiptLogoStore.folder}',
    ).listSync().map((e) => e.uri.pathSegments.last).toSet();
    expect(left.length, ReceiptLogoStore.keep);
    expect(left, contains(File(paths.last).uri.pathSegments.last));
  });

  group('legacy logo saved as a picker-cache path (startup migration)', () {
    late ReceiptLogoStore logos;
    late ReceiptTemplateStore templates;

    setUp(() {
      logos = ReceiptLogoStore(
        baseDirectory: () async => Directory('${tmp.path}/support'),
      );
      templates = ReceiptTemplateStore(
        kv: InMemoryKeyValueStore(),
        companyKey: () => 'c1',
      );
    });

    test('a cache logo is copied and the saved path updated', () async {
      final cache = await Directory('${tmp.path}/cache').create();
      final old = File('${cache.path}/image_picker9.png')
        ..writeAsBytesSync([7, 7]);
      await templates.saveCompany(CompanyReceiptConfig(logoPath: old.path));

      expect(await templates.adoptLegacyLogo(logos.adopt), isTrue);
      await cache.delete(recursive: true);
      final saved = templates.loadCompany().logoPath;
      expect(ReceiptLogoStore.isStored(saved), isTrue);
      expect(File(saved).readAsBytesSync(), [7, 7]);

      expect(
        await templates.adoptLegacyLogo(logos.adopt),
        isFalse,
        reason: 'runs once: an already stored logo is left alone',
      );
    });

    test('a cache file that is already gone keeps the old path', () async {
      final gone = '${tmp.path}/cache/image_picker_gone.png';
      await templates.saveCompany(CompanyReceiptConfig(logoPath: gone));
      expect(await templates.adoptLegacyLogo(logos.adopt), isFalse);
      expect(
        templates.loadCompany().logoPath,
        gone,
        reason: 'the designer keeps showing "logo missing"',
      );
    });

    test('no logo → nothing to do', () async {
      expect(await templates.adoptLegacyLogo(logos.adopt), isFalse);
      expect(templates.loadCompany().logoPath, isEmpty);
    });

    test('isStored accepts both separators', () {
      expect(ReceiptLogoStore.isStored(r'C:\a\receipt_logo\l.png'), isTrue);
      expect(ReceiptLogoStore.isStored('/data/x/receipt_logo/l.png'), isTrue);
      expect(ReceiptLogoStore.isStored('/data/cache/l.png'), isFalse);
    });
  });
}
