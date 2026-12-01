part of 'hive_service_impl.dart';

mixin _HiveInvoiceStore implements InvoiceCache {
  final Map<String, int> _lineKeys = {};
  Box<InvoiceProduct>? _indexedLines;
  int _nextLineKey = 0;

  Box<InvoiceProduct>? get _lines {
    final box = _HiveBoxes.invoiceLines;
    if (box != null && !identical(box, _indexedLines)) {
      _indexedLines = box;
      _lineKeys.clear();
      _nextLineKey = 0;
      for (final key in box.keys.whereType<int>()) {
        final line = box.get(key);
        if (line != null) _lineKeys[line.id] = key;
        if (key >= _nextLineKey) _nextLineKey = key + 1;
      }
    }
    return box;
  }

  BarrenInvoiceModel? get _legacyInvoice =>
      _HiveBoxes.invoice?.get(HiveServiceImpl.currentInvoiceKey);

  @override
  List<InvoiceProduct> getInvoiceLines() {
    final box = _lines;
    final legacy = _legacyInvoice;
    if (legacy != null) {
      final products = List<InvoiceProduct>.of(legacy.products);
      if (box != null) unawaited(_migrateLegacy(box, products));
      return products;
    }
    if (box == null) return [];
    final keys = box.keys.whereType<int>().toList()..sort();
    return keys.map(box.get).whereType<InvoiceProduct>().toList();
  }

  Future<void> _migrateLegacy(
    Box<InvoiceProduct> box,
    List<InvoiceProduct> products,
  ) async {
    _lineKeys.clear();
    _nextLineKey = 0;
    final entries = <int, InvoiceProduct>{};
    for (final p in products) {
      _lineKeys[p.id] = _nextLineKey;
      entries[_nextLineKey++] = p;
    }
    try {
      await box.deleteAll(
        box.keys.where((k) => k is! int || !entries.containsKey(k)).toList(),
      );
      await box.putAll(entries);
      await box.flush();
      await _HiveBoxes.invoice?.delete(HiveServiceImpl.currentInvoiceKey);
      logger('Migrated stock taking session (${products.length} lines)');
    } catch (e) {
      logger('Stock taking session migration postponed ($e)');
    }
  }

  @override
  Future<void> putInvoiceLine(InvoiceProduct line) async {
    final box = _lines;
    if (box == null) return;
    final key = _lineKeys.putIfAbsent(line.id, () => _nextLineKey++);
    await box.put(key, line);
  }

  @override
  Future<void> deleteInvoiceLine(String id) async {
    final box = _lines;
    final key = _lineKeys.remove(id);
    if (box == null || key == null) return;
    await box.delete(key);
  }

  @override
  Future<void> clearInvoice() async {
    final box = _lines;
    _lineKeys.clear();
    _nextLineKey = 0;
    await box?.clear();
    await _HiveBoxes.invoice?.delete(HiveServiceImpl.currentInvoiceKey);
    logger('Cleared cached invoice');
  }
}
