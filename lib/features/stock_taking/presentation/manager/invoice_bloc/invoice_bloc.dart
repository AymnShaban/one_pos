import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/storage/hive/hive_service_impl.dart';
import '../../../../../core/models/item_model.dart';
import '../../../../../core/utils/quantity.dart';
import '../../../../new_invoice/new_invoice_imports.dart';
import '../../../data/datasources/excel_export_service.dart';
import '../../../data/models/invoice_product.dart';
import 'invoice_event.dart';
import 'invoice_state.dart';

export 'invoice_event.dart';
export 'invoice_state.dart';

class InvoiceBloc extends Bloc<InvoiceEvent, InvoiceState> {
  final ExcelExportService _excelExportService;
  final InvoiceCache _invoiceCache;
  final ProductSearchDataSource _searchDataSource;

  final List<InvoiceProduct> _products;

  bool _isExcelExported = false;

  int _lastLineId = 0;

  InvoiceBloc({
    required ProductSearchDataSource searchDataSource,
    required InvoiceCache invoiceCache,
    ExcelExportService? excelExportService,
  }) : this._(
         searchDataSource: searchDataSource,
         invoiceCache: invoiceCache,
         excelExportService: excelExportService ?? ExcelExportService(),
         products: _persistedProducts(invoiceCache),
       );

  InvoiceBloc._({
    required ProductSearchDataSource searchDataSource,
    required InvoiceCache invoiceCache,
    required ExcelExportService excelExportService,
    required List<InvoiceProduct> products,
  }) : _searchDataSource = searchDataSource,
       _invoiceCache = invoiceCache,
       _excelExportService = excelExportService,
       _products = products,
       super(
         products.isEmpty
             ? const InvoiceInitial()
             : InvoiceLoaded(products: List.from(products)),
       ) {
    on<InvoiceProductAdded>(_onProductAdded);
    on<InvoiceProductRemoved>(_onProductRemoved);
    on<InvoiceRealQuantityUpdated>(_onRealQuantityUpdated);
    on<InvoiceCleared>(_onCleared);
    on<InvoiceExportRequested>(_onExportRequested);
  }

  static List<InvoiceProduct> _persistedProducts(InvoiceCache cache) =>
      List.of(cache.getInvoiceLines());

  String _newLineId() {
    final now = DateTime.now().microsecondsSinceEpoch;
    _lastLineId = now > _lastLineId ? now : _lastLineId + 1;
    while (_products.any((p) => p.id == '$_lastLineId')) {
      _lastLineId++;
    }
    return '$_lastLineId';
  }

  bool get isExcelExported => _isExcelExported;

  List<InvoiceProduct> get products => List.from(_products);

  InvoiceState _restoreLoaded() => _products.isEmpty
      ? const InvoiceInitial()
      : InvoiceLoaded(products: List.from(_products));

  Future<void> _onProductAdded(
    InvoiceProductAdded event,
    Emitter<InvoiceState> emit,
  ) async {
    final trimmed = event.barcode.trim();
    final realQuantity = event.realQuantity;

    if (trimmed.isEmpty || realQuantity <= 0) return;

    emit(const InvoiceSearching());

    final result = await _searchDataSource.searchByBarcode(trimmed);

    ItemModel? match;

    result.fold((_) => match = null, (items) {
      match = items.isNotEmpty ? items.first : null;
    });

    if (match == null) {
      emit(InvoiceError(message: 'product_not_found'.tr()));

      await Future.delayed(const Duration(milliseconds: 500));

      emit(_restoreLoaded());
      return;
    }

    final p = match!;
    final barcode = p.barCode.isNotEmpty ? p.barCode : trimmed;
    final existing = _products.indexWhere(
      (row) => row.productId == p.productId && row.barcode == barcode,
    );

    final InvoiceProduct changed;
    if (existing != -1) {
      final row = _products[existing];
      changed = _products[existing] = row.copyWith(
        realQuantity: Quantity.sum([row.realQuantity, realQuantity]),
      );
    } else {
      _products.add(
        changed = InvoiceProduct(
          id: _newLineId(),
          barcode: barcode,
          quantity: 1,
          productId: p.productId,
          productArName: p.productArName,
          productEnName: p.productEnName,
          stockQuantity: p.stockQuantity,
          realQuantity: Quantity.round(realQuantity),
        ),
      );
    }

    _isExcelExported = false;

    await _invoiceCache.putInvoiceLine(changed);

    emit(InvoiceLoaded(products: List.from(_products)));
  }

  void _removeProduct(String id, Emitter<InvoiceState> emit) {
    _products.removeWhere((p) => p.id == id);

    _isExcelExported = false;

    _invoiceCache.deleteInvoiceLine(id);

    emit(_restoreLoaded());
  }

  void _onProductRemoved(
    InvoiceProductRemoved event,
    Emitter<InvoiceState> emit,
  ) => _removeProduct(event.id, emit);

  void _onRealQuantityUpdated(
    InvoiceRealQuantityUpdated event,
    Emitter<InvoiceState> emit,
  ) {
    if (event.realQuantity <= 0) {
      _removeProduct(event.id, emit);
      return;
    }

    final index = _products.indexWhere((p) => p.id == event.id);

    if (index != -1) {
      final changed = _products[index] = _products[index].copyWith(
        realQuantity: Quantity.round(event.realQuantity),
      );

      _isExcelExported = false;

      _invoiceCache.putInvoiceLine(changed);

      emit(InvoiceLoaded(products: List.from(_products)));
    }
  }

  void _onCleared(InvoiceCleared event, Emitter<InvoiceState> emit) {
    _products.clear();

    _isExcelExported = false;

    _invoiceCache.clearInvoice();

    emit(const InvoiceInitial());
  }

  Future<void> _onExportRequested(
    InvoiceExportRequested event,
    Emitter<InvoiceState> emit,
  ) async {
    if (_products.isEmpty) {
      emit(InvoiceError(message: 'stock_taking.no_products_to_export'.tr()));

      emit(const InvoiceInitial());
      return;
    }

    emit(const InvoiceExporting());

    try {
      final filePath = await _excelExportService.exportInvoice(
        products: _products,
      );

      if (filePath != null) {
        _isExcelExported = true;

        emit(InvoiceExported(filePath: filePath));
      } else {
        emit(InvoiceError(message: 'stock_taking.export_cancelled'.tr()));
      }
    } catch (e) {
      emit(
        InvoiceError(
          message: 'stock_taking.export_failed'.tr(args: [e.toString()]),
        ),
      );
    }

    await Future.delayed(const Duration(milliseconds: 500));

    emit(_restoreLoaded());
  }
}
