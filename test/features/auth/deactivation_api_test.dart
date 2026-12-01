import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/network/client/dio_factory.dart';
import 'package:one_pos/features/auth/data/datasources/auth_data_source.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  final ResponseBody Function(RequestOptions o) respond;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

Future<(String?, _Adapter)> _deactivate(
  ResponseBody Function(RequestOptions o) respond,
) async {
  final adapter = _Adapter(respond);
  final source = AuthDataSourceImpl(
    dio: DioFactory.createActivationClient(
      adapter: adapter,
      enableLogging: false,
    ),
  );
  final result = await source.deactivateDevice(
    activationCode: 'AAAA-BBBB-CCCC-DDDD',
  );
  return (result.fold((l) => l.message, (_) => null), adapter);
}

void main() {
  group('Device/DeviceDeactivate', () {
    test('calls the existing endpoint with the activation code', () async {
      final (failure, adapter) = await _deactivate(
        (_) => ResponseBody.fromString('', 200),
      );
      expect(failure, isNull);
      final req = adapter.requests.single;
      expect(req.method, 'GET');
      expect(req.path, 'Device/DeviceDeactivate');
      expect(req.queryParameters['activationCode'], 'AAAA-BBBB-CCCC-DDDD');
      expect(req.headers['X-Signature'], isNotNull);
    });

    test('a success envelope is a success', () async {
      final (failure, _) = await _deactivate(
        (_) => ResponseBody.fromString('{"isSuccess":true,"value":true}', 200),
      );
      expect(failure, isNull);
    });

    test('a 200 with isSuccess false is NOT treated as deactivated', () async {
      final (failure, _) = await _deactivate(
        (_) => ResponseBody.fromString(
          '{"isSuccess":false,"error":"Invalid code"}',
          200,
        ),
      );
      expect(failure, deactivationFailedKey);
    });

    test('a server error is a failure', () async {
      final (failure, _) = await _deactivate(
        (_) => ResponseBody.fromString('oops', 500),
      );
      expect(failure, deactivationFailedKey);
    });

    test('a connection error is reported as a network failure', () async {
      final (failure, _) = await _deactivate(
        (o) => throw DioException.connectionError(
          requestOptions: o,
          reason: 'offline',
        ),
      );
      expect(failure, deactivationNetworkErrorKey);
    });
  });
}
