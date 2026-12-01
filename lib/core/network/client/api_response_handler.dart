import 'dart:convert';

import 'package:dio/dio.dart';

import '../../errors/failure.dart';
import '../handlers/dio_failure_mapper.dart';

typedef UnauthorizedHandler = void Function({String? requestAuthHeader});

class ApiResponseHandler {
  const ApiResponseHandler({
    this.onUnauthorized,
    this.publicEndpoints = const {},
  });

  final UnauthorizedHandler? onUnauthorized;

  final Set<String> publicEndpoints;

  dynamic decodeBody(dynamic raw) {
    if (raw is String) {
      try {
        return jsonDecode(raw);
      } catch (_) {
        return raw;
      }
    }
    return raw;
  }

  bool _isPublicEndpoint(RequestOptions request) {
    final path = request.path;
    return publicEndpoints.any((p) => path == p || path.endsWith(p));
  }

  Failure handleDioError(DioException error) {
    if (error.type == DioExceptionType.badResponse &&
        error.response?.statusCode == 401 &&
        !_isPublicEndpoint(error.requestOptions)) {
      onUnauthorized?.call(
        requestAuthHeader: error.requestOptions.headers['Authorization']
            ?.toString(),
      );
    }
    return DioFailureMapper.map(error);
  }
}
