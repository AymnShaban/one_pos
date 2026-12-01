import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../logging/log_redactor.dart';

class RedactingLogInterceptor extends Interceptor {
  RedactingLogInterceptor({
    this.enabled = kDebugMode,
    void Function(String line)? sink,
  }) : _sink = sink ?? debugPrint;

  final bool enabled;
  final void Function(String line) _sink;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (enabled) {
      _sink('[HTTP] --> ${options.method} ${LogRedactor.uri(options.uri)}');
      _sink('[HTTP]     headers: ${LogRedactor.headers(options.headers)}');
      if (options.data != null) {
        _sink('[HTTP]     body: ${_body(options.data)}');
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (enabled) {
      _sink(
        '[HTTP] <-- ${response.statusCode} '
        '${LogRedactor.uri(response.requestOptions.uri)}',
      );
      _sink('[HTTP]     body: ${_body(response.data)}');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (enabled) {
      _sink(
        '[HTTP] <!! ${err.type.name} ${err.response?.statusCode ?? ''} '
        '${LogRedactor.uri(err.requestOptions.uri)}',
      );
      if (err.response?.data != null) {
        _sink('[HTTP]     body: ${_body(err.response?.data)}');
      }
    }
    handler.next(err);
  }

  static String _body(Object? data) {
    if (data is FormData) {
      return 'FormData(fields: ${[for (final f in data.fields) f.key]}, '
          'files: ${[for (final f in data.files) f.key]})';
    }
    return '${LogRedactor.value(data)}';
  }
}
