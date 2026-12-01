import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/core/errors/write_outcome.dart';
import 'package:one_pos/core/network/client/api_consumer.dart';
import 'package:one_pos/core/network/client/generic_data_source.dart';
import 'package:one_pos/core/network/handlers/dio_failure_mapper.dart';
import 'package:one_pos/core/utils/helper.dart' show Status;
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';

typedef _Respond = Future<ResponseBody> Function(RequestOptions o);

class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  final _Respond respond;
  final methods = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? s,
    Future<void>? c,
  ) {
    methods.add(o.method);
    return respond(o);
  }

  @override
  void close({bool force = false}) {}
}

GenericDataSource _generic(_Adapter a) => GenericDataSource(
  BaseApiConsumer(
    dio: Dio(BaseOptions(baseUrl: 'https://api.example.invalid'))
      ..httpClientAdapter = a,
    retryDelay: Duration.zero,
  ),
);

CreateInvoiceRequest _request() => const CreateInvoiceRequest(
  invoicePatternId: 1,
  invoiceDate: '2026-11-30',
  companyBranchId: 3,
  remainder: 0,
  currencyId: 1,
  currencyRate: 1,
  totalValue: 10,
  finalValue: 10,
  payingType: 1,
  items: [],
  payWays: [],
);

DioException _err(RequestOptions o, DioExceptionType type, [Object? error]) =>
    DioException(requestOptions: o, type: type, error: error);

Future<NewInvoiceState> _submit(_Adapter a) async {
  final bloc = NewInvoiceBloc(
    dataSource: NewInvoiceDataSourceImpl(_generic(a)),
  );
  final done = bloc.stream.firstWhere(
    (s) => s.submitStatus == Status.success || s.submitStatus == Status.failure,
  );
  bloc.add(SubmitInvoice(_request()));
  final state = await done;
  await bloc.close();
  return state;
}

void main() {
  group('failure classification', () {
    final o = RequestOptions(path: '/x');

    test('a response timeout is uncertain, a connect timeout is not', () {
      expect(
        WriteOutcome.isUncertain(
          DioFailureMapper.map(_err(o, DioExceptionType.receiveTimeout)),
        ),
        isTrue,
      );
      expect(
        WriteOutcome.isUncertain(
          DioFailureMapper.map(_err(o, DioExceptionType.connectionTimeout)),
        ),
        isFalse,
      );
    });

    test('DNS / refused / unreachable never left the device', () {
      for (final msg in [
        "Failed host lookup: 'api.example.invalid'",
        'Connection refused',
        'Network is unreachable',
      ]) {
        final f = DioFailureMapper.map(
          _err(o, DioExceptionType.connectionError, SocketException(msg)),
        );
        expect(f, isA<NetworkFailure>());
        expect(WriteOutcome.isUncertain(f), isFalse, reason: msg);
      }
    });

    test('a connection lost mid-request is uncertain', () {
      final f = DioFailureMapper.map(
        _err(
          o,
          DioExceptionType.connectionError,
          const SocketException('Connection reset by peer'),
        ),
      );
      expect(f, isA<ConnectionLostFailure>());
      expect(f, isA<NetworkFailure>());
      expect(WriteOutcome.isUncertain(f), isTrue);
    });
  });

  group('invoice submission over the real data source', () {
    test('POST is never retried automatically (GET is)', () async {
      final a = _Adapter(
        (o) async => throw _err(o, DioExceptionType.receiveTimeout),
      );
      await _submit(a);
      expect(a.methods, ['POST']);

      final g = _Adapter(
        (o) async => throw _err(o, DioExceptionType.connectionTimeout),
      );
      await _generic(
        g,
      ).fetchData<Map<String, dynamic>>(endpoint: '/x', fromJson: (m) => m);
      expect(g.methods.length, greaterThan(1));
    });

    test('timeout after sending reports "result unknown", not a failure '
        'the cashier would blindly retry', () async {
      final state = await _submit(
        _Adapter((o) async => throw _err(o, DioExceptionType.receiveTimeout)),
      );
      expect(state.submitStatus, Status.failure);
      expect(state.errorMessage, NewInvoiceDataSourceImpl.unknownResultKey);
    });

    test('connection reset after sending reports "result unknown"', () async {
      final state = await _submit(
        _Adapter(
          (o) async => throw _err(
            o,
            DioExceptionType.connectionError,
            const SocketException('Connection reset by peer'),
          ),
        ),
      );
      expect(state.errorMessage, NewInvoiceDataSourceImpl.unknownResultKey);
    });

    test('offline before sending is a plain, retryable failure', () async {
      final state = await _submit(
        _Adapter(
          (o) async => throw _err(
            o,
            DioExceptionType.connectionError,
            const SocketException("Failed host lookup: 'x'"),
          ),
        ),
      );
      expect(state.submitStatus, Status.failure);
      expect(
        state.errorMessage,
        isNot(NewInvoiceDataSourceImpl.unknownResultKey),
      );
    });

    test('an unparseable 200 is "result unknown"', () async {
      final state = await _submit(
        _Adapter(
          (o) async => ResponseBody.fromString(
            'OK',
            200,
            headers: {
              Headers.contentTypeHeader: ['text/plain'],
            },
          ),
        ),
      );
      expect(state.errorMessage, NewInvoiceDataSourceImpl.unknownResultKey);
    });

    test('a gateway timeout (504) is "result unknown"', () async {
      final state = await _submit(
        _Adapter(
          (o) async => ResponseBody.fromString(
            '',
            504,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          ),
        ),
      );
      expect(state.errorMessage, NewInvoiceDataSourceImpl.unknownResultKey);
    });
  });

  test('editing an invoice twice while saving sends ONE request', () async {
    final gate = Completer<ResponseBody>();
    final a = _Adapter((o) => gate.future);
    final bloc = NewInvoiceBloc(
      dataSource: NewInvoiceDataSourceImpl(_generic(a)),
    );
    const req = EditInvoiceRequest(
      invoiceId: 5,
      invoiceNo: '12',
      invoiceDate: '2026-11-30',
      companyBranchId: 3,
      payingType: 1,
      remainder: 0,
      currencyId: 1,
      currencyRate: 1,
      totalValue: 10,
      finalValue: 10,
      items: [],
      payWays: [],
    );
    bloc.add(const EditInvoice(req));
    bloc.add(const EditInvoice(req));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    gate.complete(
      ResponseBody.fromString(
        '{"invoiceID":5}',
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      ),
    );
    await bloc.stream.firstWhere((s) => s.submitStatus == Status.success);
    expect(a.methods, ['PUT']);
    await bloc.close();
  });
}
