part of '../../invoice_collection_imports.dart';

abstract interface class InvoiceCollectionDataSource {
  Future<Either<Failure, List<BondTypeModel>>> getBondTypes();
  Future<Either<Failure, List<BondTypeModel>>> getBondTypesByBranch(
    int branchId,
  );
  Future<Either<Failure, List<Map<String, dynamic>>>> getCurrencies();
  Future<Either<Failure, List<Map<String, dynamic>>>> getPayWays();

  Future<Either<Failure, VoucherResponseModel>> addCollection(
    CollectionRequestModel request,
  );
  Future<Either<Failure, VoucherResponseModel>> editCollection(
    CollectionRequestModel request,
  );

  Future<Either<Failure, List<CollectionInvoiceRowModel>>>
  searchInvoicesByNumber(String invoiceNo);
  Future<Either<Failure, List<CollectionInvoiceRowModel>>>
  searchInvoicesByCustomerName(String name);
  Future<Either<Failure, List<CollectionInvoiceRowModel>>>
  getInvoicesByCustomer(int customerId);
}

double? parseVoucherAmount(String raw) {
  final cleaned = NumericInput.normalize(
    raw.trim().replaceAll(',', '').replaceAll('٬', ''),
  );
  if (!RegExp(r'^[0-9]+([.][0-9]+)?$').hasMatch(cleaned)) return null;
  final v = double.tryParse(cleaned);
  if (v == null || !v.isFinite || v <= 0) return null;
  return v;
}

Either<Failure, VoucherResponseModel> parseVoucherResponse(String body) {
  Map<String, dynamic> map = const {};
  try {
    final decoded = body.trim().isEmpty ? null : jsonDecode(body);
    if (decoded is Map) map = Map<String, dynamic>.from(decoded);
  } catch (_) {}
  const idKeys = ['VoucherNumber', 'voucherNumber', 'InvoiceID', 'invoiceID'];
  final hasId = idKeys.any((k) => map[k] != null);
  final message = map['message'] ?? map['Message'];
  if (!hasId && message is String && message.trim().isNotEmpty) {
    return Left(ServerFailure(message: message));
  }
  try {
    return Right(VoucherResponseModel.fromJson(map));
  } catch (_) {
    return Right(VoucherResponseModel.fromJson(const {}));
  }
}

class InvoiceCollectionDataSourceImpl implements InvoiceCollectionDataSource {
  final GenericDataSource _generic;

  InvoiceCollectionDataSourceImpl(this._generic);

  @override
  Future<Either<Failure, List<BondTypeModel>>> getBondTypes() {
    return _generic.fetchData<BondTypeModel>(
      endpoint: '/${EndPoints.getReceiptsVouchersTypes}',
      fromJson: BondTypeModel.fromJson,
    );
  }

  @override
  Future<Either<Failure, List<BondTypeModel>>> getBondTypesByBranch(
    int branchId,
  ) {
    return _generic.fetchData<BondTypeModel>(
      endpoint: '/${EndPoints.getReceiptsVouchersTypesByBranch}',
      queryParameters: {'BranchID': branchId},
      fromJson: BondTypeModel.fromJson,
    );
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getCurrencies() {
    return _generic.fetchData<Map<String, dynamic>>(
      endpoint: EndPoints.getCurrencies,
      fromJson: (json) => json,
    );
  }

  static const Map<String, String> _payWayKeys = {
    'Code_PW': 'code_PW',
    'Name_PW': 'name_PW',
    'EName_PW': 'eName_PW',
  };

  @visibleForTesting
  static Map<String, dynamic> normalizePayWay(Map<String, dynamic> json) => {
    ...json,
    for (final e in _payWayKeys.entries)
      if (json[e.key] == null && json[e.value] != null) e.key: json[e.value],
  };

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getPayWays() {
    return _generic.fetchData<Map<String, dynamic>>(
      endpoint: EndPoints.getPayWays,
      fromJson: normalizePayWay,
    );
  }

  @override
  Future<Either<Failure, VoucherResponseModel>> addCollection(
    CollectionRequestModel request,
  ) async {
    final result = await _generic.postData<String>(
      endpoint: '/${EndPoints.invoiceCollecting}',
      data: request.toMap(),
    );
    return result.fold((failure) => Left(failure), parseVoucherResponse);
  }

  @override
  Future<Either<Failure, VoucherResponseModel>> editCollection(
    CollectionRequestModel request,
  ) async {
    final result = await _generic.updateData<String>(
      endpoint: '/${EndPoints.updateInvoiceCollecting}',
      data: request.toMap(),
    );
    return result.fold((failure) => Left(failure), parseVoucherResponse);
  }

  @override
  Future<Either<Failure, List<CollectionInvoiceRowModel>>>
  searchInvoicesByNumber(String invoiceNo) {
    return _generic.fetchData<CollectionInvoiceRowModel>(
      endpoint: '/${EndPoints.getSalesInvoiceByNumber}',
      queryParameters: {'InvoiceNo': invoiceNo},
      fromJson: CollectionInvoiceRowModel.fromJson,
    );
  }

  @override
  Future<Either<Failure, List<CollectionInvoiceRowModel>>>
  searchInvoicesByCustomerName(String name) {
    return _generic.fetchData<CollectionInvoiceRowModel>(
      endpoint: '/${EndPoints.getSalesInvoiceByCustomerName}',
      queryParameters: {'CustomerName': name},
      fromJson: CollectionInvoiceRowModel.fromJson,
    );
  }

  @override
  Future<Either<Failure, List<CollectionInvoiceRowModel>>>
  getInvoicesByCustomer(int customerId) {
    return _generic.fetchData<CollectionInvoiceRowModel>(
      endpoint: '/${EndPoints.getAllSalesInvoicesByCustomerId}',
      queryParameters: {'CustomerID': customerId},
      fromJson: CollectionInvoiceRowModel.fromJson,
    );
  }
}
