import 'package:dio/dio.dart';

import '../config/base_url_provider.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required BaseUrlProvider baseUrlProvider,
    required String? Function() tokenReader,
  }) : _baseUrl = baseUrlProvider,
       _token = tokenReader;

  final BaseUrlProvider _baseUrl;
  final String? Function() _token;

  static const String authorizationHeader = 'Authorization';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.baseUrl = _baseUrl.resolve();

    final token = _token();
    if (token != null && token.isNotEmpty) {
      if (_baseUrl.isTrustedOrigin(options.uri)) {
        options.headers[authorizationHeader] = 'Bearer $token';
      } else {
        final existing = options.headers[authorizationHeader];
        if (existing == 'Bearer $token') {
          options.headers.remove(authorizationHeader);
        }
      }
    }
    handler.next(options);
  }
}
