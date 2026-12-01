import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class NetworkSimInterceptor extends Interceptor {
  NetworkSimInterceptor({Random? random}) : _random = random ?? Random();

  static const bool enabled = bool.fromEnvironment('NET_SIM');

  static const String startKey = 'net_sim_start';

  static const String decodeKey = 'net_sim_decode_ms';

  final Random _random;
  String _mode = 'off';
  DateTime _readAt = DateTime(2000);

  Future<String> _currentMode() async {
    final now = DateTime.now();
    if (now.difference(_readAt) < const Duration(seconds: 2)) return _mode;
    _readAt = now;
    try {
      final dir = await getExternalStorageDirectory();
      final file = File('${dir?.path}/netsim.txt');
      _mode = await file.exists() ? (await file.readAsString()).trim() : 'off';
    } catch (_) {
      _mode = 'off';
    }
    return _mode;
  }

  Future<void> _delay(int ms) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.extra[startKey] = DateTime.now().millisecondsSinceEpoch;
    final mode = await _currentMode();
    if (mode == 'offline') {
      _trace(options, 'BLOCKED', 0);
      handler.reject(
        DioException.connectionError(
          requestOptions: options,
          reason: 'net_sim: connection dropped',
        ),
      );
      return;
    }
    if (mode == 'hang') {
      await _delay(35000);
    }
    if (mode == 'empty') {
      _trace(options, 'EMPTY', 0);
      handler.resolve(
        Response<dynamic>(
          requestOptions: options,
          statusCode: 200,
          data: options.method == 'GET' ? <dynamic>[] : <String, dynamic>{},
        ),
      );
      return;
    }
    if (mode == 'error') {
      _trace(options, 'HTTP500', 0);
      handler.reject(
        DioException.badResponse(
          statusCode: 500,
          requestOptions: options,
          response: Response<dynamic>(
            requestOptions: options,
            statusCode: 500,
            data: {'message': 'Internal Server Error'},
          ),
        ),
      );
      return;
    }
    if (mode == 'slow') {
      await _delay(1500 + _random.nextInt(1000));
    } else if (mode == 'unstable') {
      await _delay(300 + _random.nextInt(2500));
      if (_random.nextInt(100) < 30) {
        _trace(options, 'DROPPED', 0);
        handler.reject(
          DioException.connectionError(
            requestOptions: options,
            reason: 'net_sim: connection dropped',
          ),
        );
        return;
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final bytes = _size(response);
    final mode = await _currentMode();
    if (mode == 'slow') await _delay(bytes ~/ 40);
    _trace(response.requestOptions, '${response.statusCode}', bytes);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _trace(err.requestOptions, 'ERR ${err.type.name}', 0);
    handler.next(err);
  }

  int _size(Response<dynamic> r) {
    final header = r.headers.value(Headers.contentLengthHeader);
    final parsed = int.tryParse(header ?? '');
    if (parsed != null) return parsed;
    final data = r.data;
    if (data is String) return data.length;
    if (data is List<int>) return data.length;
    if (data is Map || data is List) {
      return utf8.encode(jsonEncode(data)).length;
    }
    return -1;
  }

  void _trace(RequestOptions o, String status, int bytes) {
    final start = o.extra[startKey] as int?;
    final ms = start == null
        ? -1
        : DateTime.now().millisecondsSinceEpoch - start;
    final decode = o.extra[decodeKey];
    debugPrint(
      'OnePosNet ${o.method} ${o.uri.path} status=$status ms=$ms '
      '${decode ?? 'ttfb=? download=? decode=?'} bytes=$bytes mode=$_mode',
    );
  }
}

class TimingTransformer extends BackgroundTransformer {
  @override
  Future<dynamic> transformResponse(
    RequestOptions options,
    ResponseBody responseBody,
  ) async {
    final started = options.extra[NetworkSimInterceptor.startKey] as int?;
    final headersAt = DateTime.now().millisecondsSinceEpoch;
    var bodyAt = headersAt;
    final body = ResponseBody(
      responseBody.stream.transform(
        StreamTransformer<Uint8List, Uint8List>.fromHandlers(
          handleDone: (sink) {
            bodyAt = DateTime.now().millisecondsSinceEpoch;
            sink.close();
          },
        ),
      ),
      responseBody.statusCode,
      headers: responseBody.headers,
      statusMessage: responseBody.statusMessage,
      isRedirect: responseBody.isRedirect,
      redirects: responseBody.redirects,
    );
    final result = await super.transformResponse(options, body);
    final end = DateTime.now().millisecondsSinceEpoch;
    options.extra[NetworkSimInterceptor.decodeKey] =
        'ttfb=${started == null ? -1 : headersAt - started} '
        'download=${bodyAt - headersAt} decode=${end - bodyAt}';
    return result;
  }
}
