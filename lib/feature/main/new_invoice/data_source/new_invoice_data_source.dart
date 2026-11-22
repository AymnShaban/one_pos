part of '../new_invoice_imports.dart';

abstract interface class NewInvoiceDataSource {
  Future<Either<Failure, List<PaymentWayModel>>> getPayWays();
  Future<Either<Failure, int>> getLastInvoiceId(int patternId);
  Future<Either<Failure, String>> createInvoice(CreateInvoiceRequest request);
  Future<Either<Failure, String>> editInvoice(EditInvoiceRequest request);
  Future<Either<Failure, InvoiceDetailsModel>> getInvoiceForEdit({
    required int invoiceId,
    required int invoiceNo,
  });
}

class NewInvoiceDataSourceImpl implements NewInvoiceDataSource {
  final GenericDataSource _genericDataSource;

  NewInvoiceDataSourceImpl(this._genericDataSource);

  /// Error key used when the server answered 2xx but without a usable
  /// invoice id/number: the invoice MAY exist, so the basket must be kept and
  /// the user told to check the invoices list before retrying (POS-006).
  static const String unknownResultKey = 'invoice_result_unknown';

  /// Extracts (invoiceId, invoiceNo) from a create-invoice response, or null
  /// when the response is not an explicit success (POS-006).
  static (int, int)? parseCreatedInvoice(String? body) {
    if (body == null || body.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map) return null;
      final id = num.tryParse(
        '${decoded['invoiceID'] ?? decoded['InvoiceID'] ?? ''}',
      );
      final no = num.tryParse(
        '${decoded['invoiceNo'] ?? decoded['InvoiceNo'] ?? ''}',
      );
      if (id == null || no == null || id <= 0) return null;
      return (id.toInt(), no.toInt());
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Either<Failure, List<PaymentWayModel>>> getPayWays() {
    return _genericDataSource.fetchData<PaymentWayModel>(
      endpoint: EndPoints.getPayWays,
      fromJson: PaymentWayModel.fromJson,
    );
  }

  @override
  Future<Either<Failure, int>> getLastInvoiceId(int patternId) async {
    final result = await _genericDataSource.fetchResult<String>(
      endpoint: EndPoints.getLastInvoiceByPattern,
      queryParameters: {'InvoiceID': patternId},
    );
    // API-016: an unparseable answer is an error, not "invoice number 1".
    return result.fold((failure) => Left(failure), (data) {
      final last = int.tryParse(data.trim());
      return last == null
          ? Left(ParsingFailure(message: 'Unexpected last-invoice response'))
          : Right(last + 1);
    });
  }

  @override
  Future<Either<Failure, String>> createInvoice(
    CreateInvoiceRequest request,
  ) async {
    if (kDebugMode) {
      debugPrint("Creating invoice with data: ${request.toJson()}");
    }
    final result = await _genericDataSource.postData<String>(
      endpoint: EndPoints.createSalesInvoice,
      data: {
        "invoiceID": request.invoicePatternId,
        "invoiceDate": request.invoiceDate,
        "companyBranchID": request.companyBranchId,
        "remainder": request.remainder,
        "prePaid": request.prePaid,
        "currencyID": request.currencyId,
        "rate": request.currencyRate,
        "customerID": request.customerId,
        "totalValue": request.totalValue,
        "totalAddition": request.totalAddition,
        "totalDiscount": request.totalDiscount,
        "finalValue": request.finalValue,
        "payingType": request.payingType,
        "salesInvoiceItems": request.items
            .map((e) => e.toInvoiceJson())
            .toList(),
        "salesInvoicePayWays": request.payWays.map((e) => e.toJson()).toList(),
        "address": request.address,
        "createdBy": request.createdBy,
        "latitude": request.latitude,
        "longitude": request.longitude,
      },
    );
    // POS-006: only an explicit invoice id counts as success.
    return result.fold(
      (failure) => Left(failure),
      (body) => parseCreatedInvoice(body) == null
          ? Left(ServerFailure(message: unknownResultKey))
          : Right(body),
    );
  }

  @override
  Future<Either<Failure, String>> editInvoice(EditInvoiceRequest request) {
    return _genericDataSource.updateData<String>(
      endpoint: EndPoints.editSalesInvoice,
      data: request.toJson(),
    );
  }

  @override
  Future<Either<Failure, InvoiceDetailsModel>> getInvoiceForEdit({
    required int invoiceId,
    required int invoiceNo,
  }) {
    return _genericDataSource.fetchResult<InvoiceDetailsModel>(
      endpoint: EndPoints.getInvoiceForEdit,
      queryParameters: {'invoiceId': invoiceId, 'invoiceNo': invoiceNo},
      fromJson: InvoiceDetailsModel.fromJson,
    );
  }
}
