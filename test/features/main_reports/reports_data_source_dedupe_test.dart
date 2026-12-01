import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/cache/lookup_cache.dart';
import 'package:one_pos/core/network/client/generic_data_source.dart';
import 'package:one_pos/core/network/client/api_consumer.dart';
import 'package:one_pos/features/main_reports/expense_analysis/data/models/expense_report_request_model.dart';
import 'package:one_pos/features/main_reports/shared/data/datasources/reports_data_source.dart';

class _GatedAdapter implements HttpClientAdapter {
  int calls = 0;
  Completer<void> gate = Completer<void>();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    await gate.future;
    return ResponseBody.fromString(
      '{"accounts": [], "monthlyTotals": {}, "grandTotal": 42}',
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _GatedAdapter adapter;
  late MainReportsDataSource dataSource;

  ExpenseReportRequestModel request(int accountId) => ExpenseReportRequestModel(
    accountId: accountId,
    startDate: DateTime(2026, 1, 1),
    endDate: DateTime(2026, 1, 31),
  );

  setUp(() {
    adapter = _GatedAdapter();
    dataSource = MainReportsDataSource(
      genericDataSource: GenericDataSource(
        BaseApiConsumer(
          dio: Dio(BaseOptions(baseUrl: 'https://api.example.invalid'))
            ..httpClientAdapter = adapter,
          retryDelay: Duration.zero,
        ),
      ),
    );
  });

  test('identical requests in flight share a single HTTP call', () async {
    final first = dataSource.getExpenseReport(request(7));
    final second = dataSource.getExpenseReport(request(7));
    await pumpEventQueue();
    adapter.gate.complete();

    final results = await Future.wait([first, second]);

    expect(adapter.calls, 1);
    expect(identical(first, second), isTrue);
    expect(identical(results.first, results.last), isTrue);
  });

  test(
    'a completed request is not cached: the next one hits the server',
    () async {
      adapter.gate.complete();
      await dataSource.getExpenseReport(request(7));
      await dataSource.getExpenseReport(request(7));

      expect(adapter.calls, 2);
    },
  );

  _sessionScopeTests();

  test('requests with different parameters are sent separately', () async {
    final first = dataSource.getExpenseReport(request(7));
    final second = dataSource.getExpenseReport(request(8));
    await pumpEventQueue();
    adapter.gate.complete();
    await Future.wait([first, second]);

    expect(adapter.calls, 2);
  });
}

void _sessionScopeTests() {
  test(
    'a request in flight is not shared with the next session after logout',
    () async {
      final adapter = _GatedAdapter();
      final cache = LookupCache();
      final dataSource = MainReportsDataSource(
        genericDataSource: GenericDataSource(
          BaseApiConsumer(
            dio: Dio(BaseOptions(baseUrl: 'https://api.example.invalid'))
              ..httpClientAdapter = adapter,
            retryDelay: Duration.zero,
          ),
        ),
        sessionGeneration: () => cache.generation,
      );
      final request = ExpenseReportRequestModel(
        accountId: 7,
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 1, 31),
      );

      final first = dataSource.getExpenseReport(request);
      await pumpEventQueue();
      cache.clear();
      final second = dataSource.getExpenseReport(request);
      await pumpEventQueue();
      adapter.gate.complete();
      await Future.wait([first, second]);

      expect(identical(first, second), isFalse);
      expect(adapter.calls, 2);
    },
  );
}
