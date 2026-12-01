import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/cache/lookup_cache.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/network/client/api_consumer.dart';
import 'package:one_pos/core/network/client/generic_data_source.dart';
import 'package:one_pos/features/entries/entries_imports.dart'
    show EntriesDataSourceImpl;

class _Adapter implements HttpClientAdapter {
  int calls = 0;
  bool fail = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? s,
    Future<void>? c,
  ) async {
    calls++;
    if (fail) {
      throw DioException(
        requestOptions: o,
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: o, statusCode: 500),
      );
    }
    return ResponseBody.fromString(
      '[{"acID":1,"acCode":"1","acName":"A"},{"acID":2,"acCode":"2","acName":"B"}]',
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
  late _Adapter adapter;
  late LookupCache cache;
  late EntriesDataSourceImpl ds;

  setUp(() {
    adapter = _Adapter();
    cache = LookupCache();
    ds = EntriesDataSourceImpl(
      GenericDataSource(
        BaseApiConsumer(
          dio: Dio(BaseOptions(baseUrl: 'https://api.example.invalid'))
            ..httpClientAdapter = adapter,
          retryDelay: Duration.zero,
          maxRetries: 0,
        ),
      ),
      cache: cache,
    );
  });

  test(
    'switching voucher types does not re-download the account list',
    () async {
      final a = await ds.getAllAccounts();
      final b = await ds.getAllAccounts();
      expect(a.isError, isFalse);
      expect(b.getOrThrow().length, 2);
      expect(adapter.calls, 1);
    },
  );

  test('logout (cache cleared) loads the list again', () async {
    await ds.getAllAccounts();
    cache.clear();
    await ds.getAllAccounts();
    expect(adapter.calls, 2);
  });

  test('a failed load is not cached', () async {
    adapter.fail = true;
    expect((await ds.getAllAccounts()).isError, isTrue);
    adapter.fail = false;
    expect((await ds.getAllAccounts()).isError, isFalse);
    expect(adapter.calls, 2);
  });
}
