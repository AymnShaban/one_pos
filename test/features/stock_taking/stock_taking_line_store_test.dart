import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:one_pos/core/models/barren_invoice_model.dart';
import 'package:one_pos/core/storage/hive/hive_service_impl.dart';
import 'package:one_pos/features/stock_taking/data/models/invoice_product.dart';

InvoiceProduct _line(String id, {num real = 1}) => InvoiceProduct(
  id: id,
  barcode: 'B$id',
  quantity: 1,
  productId: id.hashCode,
  stockQuantity: 5,
  realQuantity: real,
);

int _bytesOf(String dir, String prefix) => Directory(dir)
    .listSync()
    .whereType<File>()
    .where((f) => f.uri.pathSegments.last.startsWith(prefix))
    .fold(0, (n, f) => n + f.lengthSync());

String _legacyName() =>
    HiveServiceImpl.encryption!.encryptedNameOf(HiveServiceImpl.invoiceBoxName);

void main() {
  late Directory tmp;
  final cache = HiveServiceImpl.instance;

  Future<void> reopen() async {
    await Hive.close();
    await HiveServiceImpl.initAt(tmp.path);
  }

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('stock_lines');
    await HiveServiceImpl.initAt(tmp.path);
  });

  tearDown(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  test('lines keep scan order, edits and removals across a restart', () async {
    await cache.putInvoiceLine(_line('a'));
    await cache.putInvoiceLine(_line('b'));
    await cache.putInvoiceLine(_line('c'));
    await cache.putInvoiceLine(_line('b', real: 4));
    await cache.deleteInvoiceLine('a');
    await reopen();

    var lines = cache.getInvoiceLines();
    expect(lines.map((l) => l.id), ['b', 'c']);
    expect(lines.first.realQuantity, 4);

    await cache.putInvoiceLine(_line('d'));
    await cache.putInvoiceLine(_line('c', real: 9));
    await reopen();
    lines = cache.getInvoiceLines();
    expect(lines.map((l) => l.id), ['b', 'c', 'd']);
    expect(lines[1].realQuantity, 9);
  });

  test('each scan writes one line, not the whole session', () async {
    for (var i = 0; i < 200; i++) {
      await cache.putInvoiceLine(_line('$i'));
    }
    final before = _bytesOf(tmp.path, HiveServiceImpl.invoiceLinesBoxName);
    await cache.putInvoiceLine(_line('200'));
    final growth =
        _bytesOf(tmp.path, HiveServiceImpl.invoiceLinesBoxName) - before;
    expect(growth, greaterThan(0));
    expect(growth, lessThan(400));
  });

  test('a saved legacy session is migrated once and keeps its order', () async {
    final legacy = [_line('x'), _line('y', real: 2), _line('z')];
    await Hive.box<BarrenInvoiceModel>(_legacyName()).put(
      HiveServiceImpl.currentInvoiceKey,
      BarrenInvoiceModel(savedAt: DateTime(2026), products: legacy),
    );
    await reopen();

    expect(cache.getInvoiceLines().map((l) => l.id), ['x', 'y', 'z']);
    await cache.putInvoiceLine(_line('w'));
    final legacyBox = Hive.box<BarrenInvoiceModel>(_legacyName());
    for (var i = 0; i < 200; i++) {
      if (!legacyBox.containsKey(HiveServiceImpl.currentInvoiceKey)) break;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    await reopen();

    expect(
      Hive.box<BarrenInvoiceModel>(
        _legacyName(),
      ).get(HiveServiceImpl.currentInvoiceKey),
      isNull,
    );
    final lines = cache.getInvoiceLines();
    expect(lines.map((l) => l.id), ['x', 'y', 'z', 'w']);
    expect(lines[1].realQuantity, 2);
  });

  test('clearing removes the lines and any legacy session', () async {
    await cache.putInvoiceLine(_line('a'));
    await cache.clearInvoice();
    await reopen();
    expect(cache.getInvoiceLines(), isEmpty);
    await cache.putInvoiceLine(_line('n'));
    expect(cache.getInvoiceLines().map((l) => l.id), ['n']);
  });
}
