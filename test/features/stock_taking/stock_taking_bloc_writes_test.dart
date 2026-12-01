import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/core/storage/hive/hive_service_impl.dart';
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';
import 'package:one_pos/features/stock_taking/data/models/invoice_product.dart';
import 'package:one_pos/features/stock_taking/presentation/manager/invoice_bloc/invoice_bloc.dart';

class _Search extends Fake implements ProductSearchDataSource {
  @override
  Future<Either<Failure, List<ItemModel>>> searchByBarcode(
    String barcode,
  ) async {
    final id = int.parse(barcode.substring(1));
    return Right([
      const ItemModel.empty().copyWith(
        productId: id,
        barCode: barcode,
        stockQuantity: 10,
      ),
    ]);
  }
}

class _RecordingCache implements InvoiceCache {
  _RecordingCache([List<InvoiceProduct> initial = const []])
    : stored = {for (final l in initial) l.id: l};

  final Map<String, InvoiceProduct> stored;
  final writes = <String>[];

  @override
  List<InvoiceProduct> getInvoiceLines() => stored.values.toList();

  @override
  Future<void> putInvoiceLine(InvoiceProduct line) async {
    writes.add('put:${line.barcode}:${line.realQuantity}');
    stored[line.id] = line;
  }

  @override
  Future<void> deleteInvoiceLine(String id) async {
    writes.add('delete:${stored[id]?.barcode}');
    stored.remove(id);
  }

  @override
  Future<void> clearInvoice() async {
    writes.add('clear');
    stored.clear();
  }
}

void main() {
  Future<void> scan(InvoiceBloc bloc, String barcode, num qty) async {
    final loaded = bloc.stream.firstWhere((s) => s is InvoiceLoaded);
    bloc.add(InvoiceProductAdded(barcode, realQuantity: qty));
    await loaded;
  }

  test('every scan persists only the line it changed', () async {
    final cache = _RecordingCache();
    final bloc = InvoiceBloc(searchDataSource: _Search(), invoiceCache: cache);
    addTearDown(bloc.close);

    for (var i = 1; i <= 50; i++) {
      await scan(bloc, 'B$i', 1);
    }
    await scan(bloc, 'B7', 2);

    expect(cache.writes, hasLength(51));
    expect(cache.writes.last, 'put:B7:3');
    expect(bloc.products.map((p) => p.barcode).take(3), ['B1', 'B2', 'B3']);
    expect(cache.getInvoiceLines().map((p) => p.barcode), [
      for (var i = 1; i <= 50; i++) 'B$i',
    ]);
  });

  test('edits and removals touch one line and keep memory in sync', () async {
    final cache = _RecordingCache();
    final bloc = InvoiceBloc(searchDataSource: _Search(), invoiceCache: cache);
    addTearDown(bloc.close);
    await scan(bloc, 'B1', 1);
    await scan(bloc, 'B2', 1);
    final b1 = bloc.products.first;
    final b2 = bloc.products.last;
    cache.writes.clear();

    bloc.add(InvoiceRealQuantityUpdated(b1.id, 6));
    await bloc.stream.firstWhere((s) => s is InvoiceLoaded);
    bloc.add(InvoiceProductRemoved(b2.id));
    await pumpEventQueue();

    expect(cache.writes, ['put:B1:6', 'delete:B2']);
    expect(bloc.products.single.realQuantity, 6);
    expect(cache.getInvoiceLines().single.realQuantity, 6);
  });

  test('a restored session continues in the saved order', () async {
    final saved = [
      const InvoiceProduct(id: '1', barcode: 'B9', quantity: 1, productId: 9),
      const InvoiceProduct(id: '2', barcode: 'B4', quantity: 1, productId: 4),
    ];
    final cache = _RecordingCache(saved);
    final bloc = InvoiceBloc(searchDataSource: _Search(), invoiceCache: cache);
    addTearDown(bloc.close);
    expect(bloc.state, isA<InvoiceLoaded>());
    await scan(bloc, 'B5', 1);
    expect(bloc.products.map((p) => p.barcode), ['B9', 'B4', 'B5']);
    expect(cache.writes, ['put:B5:1']);
  });
}
