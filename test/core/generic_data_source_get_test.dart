import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/network/client/generic_data_source.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/core/network/client/api_consumer.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.body);
  final String body;
  final uris = <Uri>[];
  final bodies = <Object?>[];
  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? s,
    Future<void>? c,
  ) async {
    uris.add(o.uri);
    bodies.add(o.data);
    return ResponseBody.fromString(
      body,
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

GenericDataSource _ds(_Adapter a) => GenericDataSource(
  BaseApiConsumer(
    dio: Dio(BaseOptions(baseUrl: 'https://api.example.invalid'))
      ..httpClientAdapter = a,
    retryDelay: Duration.zero,
  ),
);

void main() {
  test('fetchResult drops null/empty query values and sends no body', () async {
    final a = _Adapter('{"id": 5}');
    final r = await _ds(a).fetchResult<Map<String, dynamic>>(
      endpoint: '/x',
      queryParameters: {'invoiceId': 3, 'invoiceNo': null, 'q': ''},
      fromJson: (m) => m,
    );
    expect(r.fold((_) => null, (m) => m['id']), 5);
    expect(a.uris.single.queryParameters, {'invoiceId': '3'});
    expect(a.bodies.single, isNull);
  });

  test('fetchData uses the same sanitizer and sends no body', () async {
    final a = _Adapter('[{"id": 1}]');
    await _ds(a).fetchData<Map<String, dynamic>>(
      endpoint: '/x',
      queryParameters: {'a': 1, 'b': null, 'c': ''},
      fromJson: (m) => m,
    );
    expect(a.uris.single.queryParameters, {'a': '1'});
    expect(a.bodies.single, isNull);
  });

  test('fetchResult: a list where an object is expected is a failure, not a '
      'model full of defaults', () async {
    final a = _Adapter('[{"id": 1}, {"id": 2}]');
    var built = false;
    final r = await _ds(a).fetchResult<Map<String, dynamic>>(
      endpoint: '/x',
      fromJson: (m) {
        built = true;
        return m;
      },
    );
    expect(r.fold((f) => f, (_) => null), isA<ParsingFailure>());
    expect(built, isFalse);
  });

  test('fetchResult<String> still accepts a bare value', () async {
    final a = _Adapter('42');
    final r = await _ds(a).fetchResult<String>(endpoint: '/last');
    expect(r.fold((_) => null, (s) => s), '42');
  });

  group('API-002: fetchData response shapes', () {
    Future<Object?> fetch(String body) async {
      final r = await _ds(
        _Adapter(body),
      ).fetchData<Map<String, dynamic>>(endpoint: '/x', fromJson: (m) => m);
      return r.fold((f) => f, (items) => items);
    }

    test('a plain list and wrapped lists are decoded', () async {
      expect(await fetch('[{"id": 1}]'), hasLength(1));
      expect(await fetch('{"data": [{"id": 1}, {"id": 2}]}'), hasLength(2));
      expect(await fetch('{"result": [{"id": 1}]}'), hasLength(1));
    });

    test('an explicitly empty payload is an empty list', () async {
      expect(await fetch('{"data": null}'), isEmpty);
      expect(await fetch('[]'), isEmpty);
    });

    test('an unknown object is a parsing failure, not an empty list', () async {
      expect(await fetch('{"message": "x"}'), isA<ParsingFailure>());
      expect(await fetch('{"data": {"id": 1}}'), isA<ParsingFailure>());
    });
  });

  test(
    'SEC-015: a parsing failure never exposes the endpoint or exception',
    () async {
      final r = await _ds(_Adapter('{"message": "x"}'))
          .fetchData<Map<String, dynamic>>(
            endpoint: '/api/secret/endpoint',
            fromJson: (m) => m,
          );
      final message = r.fold((f) => f.message, (_) => '');
      expect(message, isNotEmpty);
      expect(message, isNot(contains('/api/secret/endpoint')));
      expect(message, isNot(contains('Exception')));
    },
  );
}
