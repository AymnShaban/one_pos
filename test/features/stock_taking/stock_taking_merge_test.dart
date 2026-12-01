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
    final id = barcode == 'B2' ? 2 : 1;
    return Right([
      const ItemModel.empty().copyWith(
        productId: id,
        barCode: 'B$id',
        productArName: 'صنف $id',
        productEnName: 'Item $id',
        stockQuantity: 10,
      ),
    ]);
  }
}

class _Cache implements InvoiceCache {
  final lines = <String, InvoiceProduct>{};
  @override
  List<InvoiceProduct> getInvoiceLines() => lines.values.toList();
  @override
  Future<void> putInvoiceLine(InvoiceProduct line) async =>
      lines[line.id] = line;
  @override
  Future<void> deleteInvoiceLine(String id) async => lines.remove(id);
  @override
  Future<void> clearInvoice() async => lines.clear();
}

void main() {
  Future<InvoiceBloc> scan(List<(String, num)> scans) async {
    final bloc = InvoiceBloc(
      searchDataSource: _Search(),
      invoiceCache: _Cache(),
    );
    for (final (barcode, qty) in scans) {
      bloc.add(InvoiceProductAdded(barcode, realQuantity: qty));
      await bloc.stream.firstWhere((s) => s is InvoiceLoaded);
    }
    return bloc;
  }

  test(
    'POS-012: scanning the same item again adds to its counted row',
    () async {
      final bloc = await scan([('B1', 2), ('B2', 1), ('B1', 1.5)]);
      final rows = bloc.products;
      expect(rows.length, 2);
      expect(rows.firstWhere((r) => r.productId == 1).realQuantity, 3.5);
      expect(rows.firstWhere((r) => r.productId == 2).realQuantity, 1);
      await bloc.close();
    },
  );

  test('POS-012: different items keep separate rows', () async {
    final bloc = await scan([('B1', 1), ('B2', 1)]);
    expect(bloc.products.map((r) => r.productId), [1, 2]);
    await bloc.close();
  });
}
