import 'dart:convert';
import 'dart:developer';
import 'package:dio/dio.dart';
import 'either.dart';
import 'failure.dart';

abstract final class ApiConsumer {
  Future<Either<Failure, dynamic>> get(
    String url, {
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? data,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  });

  Future<Either<Failure, dynamic>> post(
    String url, {
    Map<String, dynamic>? data,
    FormData? formData,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  });

  Future<Either<Failure, dynamic>> patch(
    String url, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  });

  Future<Either<Failure, dynamic>> put(
    String url, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool formData = false,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  });

  Future<Either<Failure, dynamic>> delete(
    String url, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  });

  Future<Either<Failure, String>> downloadFile({
    required String url,
    required String savePath,
    ProgressCallback? onReceiveProgress,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  });

  Future<Either<Failure, dynamic>> head(
    String url, {
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  });

  Future<Either<Failure, dynamic>> uploadFile(
    String url, {
    required Map<String, dynamic> formData,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  });

  void addInterceptor(Interceptor interceptor);

  Future<Either<Failure, dynamic>> retryApiCall(
    Future<Either<Failure, dynamic>> Function() apiCall, {
    int retryCount = 0,
  });
}

/// Called by [BaseApiConsumer] when an authenticated request gets HTTP 401.
/// Receives the `Authorization` header the failing request carried so the
/// session layer can ignore 401s for stale tokens.
typedef UnauthorizedHandler = void Function({String? requestAuthHeader});

/// Plain JSON over Bearer JWT. The token itself is injected by the Dio
/// interceptor registered in the service locator — this consumer no longer
/// knows about Basic auth, encryption keys, or per-request encrypt flags.
final class BaseApiConsumer implements ApiConsumer {
  final Dio _dio;
  final int maxRetries;
  final Duration retryDelay;

  /// Session-expiry hook for HTTP 401 (see [UnauthorizedHandler]).
  final UnauthorizedHandler? onUnauthorized;

  /// Endpoints that are public (e.g. login). A 401 from these is a normal
  /// "wrong credentials" answer, never an expired session.
  final Set<String> publicEndpoints;

  BaseApiConsumer({
    required Dio dio,
    this.maxRetries = 2,
    this.retryDelay = const Duration(seconds: 2),
    this.onUnauthorized,
    this.publicEndpoints = const {},
  }) : _dio = dio;

  /// Only transient failures are worth retrying: connection errors, timeouts
  /// and 502/503/504. Never 4xx, never a cancelled request, never a parsing
  /// or business error (API-001).
  static bool isRetryable(Failure failure) =>
      failure is NetworkFailure ||
      failure is RequestTimeOutFailure ||
      failure is SendTimeOutFailure ||
      failure is ServiceUnavailableFailure;

  @override
  Future<Either<Failure, dynamic>> retryApiCall(
    Future<Either<Failure, dynamic>> Function() apiCall, {
    int retryCount = 0,
  }) async {
    final result = await apiCall();
    return result.fold((failure) async {
      if (retryCount < maxRetries && isRetryable(failure)) {
        log("API failed, retrying attempt #${retryCount + 1}");
        await Future.delayed(retryDelay);
        return retryApiCall(apiCall, retryCount: retryCount + 1);
      } else {
        log("Max retries reached, API failed: ${failure.message}");
        return Left(failure);
      }
    }, (success) => Right(success));
  }

  @override
  Future<Either<Failure, dynamic>> get(
    String url, {
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? data,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    Future<Either<Failure, dynamic>> apiCall() async {
      try {
        final response = await _dio.get(
          url,
          queryParameters: queryParameters,
          options: Options(headers: headers),
          cancelToken: cancelToken,
          data: data,
          onReceiveProgress: onReceiveProgress,
        );
        return Right(_wrapBody(response.data));
      } on DioException catch (e) {
        log(e.toString());
        return Left(_handleDioError(e));
      } catch (e) {
        return Left(
          UnknownFailure(message: 'An unexpected error occurred: $e'),
        );
      }
    }

    return await retryApiCall(apiCall);
  }

  @override
  Future<Either<Failure, dynamic>> head(
    String url, {
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.head(
        url,
        queryParameters: queryParameters,
        options: Options(headers: headers),
        cancelToken: cancelToken,
      );
      return Right(_wrapBody(response.data));
    } on DioException catch (e) {
      log(e.toString());
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(UnknownFailure(message: 'An unexpected error occurred: $e'));
    }
  }

  @override
  Future<Either<Failure, dynamic>> patch(
    String url, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.patch(
        url,
        queryParameters: queryParameters,
        options: Options(headers: headers),
        cancelToken: cancelToken,
        data: data,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return Right(_wrapBody(response.data));
    } on DioException catch (e) {
      log(e.toString());
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(UnknownFailure(message: 'An unexpected error occurred: $e'));
    }
  }

  @override
  Future<Either<Failure, dynamic>> post(
    String url, {
    Map<String, dynamic>? data,
    FormData? formData,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.post(
        url,
        queryParameters: queryParameters,
        options: Options(headers: headers),
        data: formData ?? data,
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
      return Right(_wrapBody(response.data));
    } on DioException catch (e) {
      log('left $e');
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(UnknownFailure(message: 'An unexpected error occurred: $e'));
    }
  }

  @override
  Future<Either<Failure, dynamic>> put(
    String url, {
    Object? data,
    bool formData = false,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      dynamic requestData = data;
      if (formData && data is Map<String, dynamic>) {
        requestData = FormData.fromMap(data);
      }
      final response = await _dio.put(
        url,
        queryParameters: queryParameters,
        options: Options(headers: headers),
        cancelToken: cancelToken,
        data: requestData,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return Right(_wrapBody(response.data));
    } on DioException catch (e) {
      log(e.toString());
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(UnknownFailure(message: 'An unexpected error occurred: $e'));
    }
  }

  @override
  Future<Either<Failure, dynamic>> delete(
    String url, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.delete(
        url,
        queryParameters: queryParameters,
        data: data,
        options: Options(headers: headers),
        cancelToken: cancelToken,
      );
      return Right(_wrapBody(response.data));
    } on DioException catch (e) {
      log(e.toString());
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(UnknownFailure(message: 'An unexpected error occurred: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> downloadFile({
    required String url,
    required String savePath,
    ProgressCallback? onReceiveProgress,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      await _dio.download(
        url,
        savePath,
        onReceiveProgress: onReceiveProgress,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return Right(savePath);
    } on DioException catch (e) {
      log(e.toString());
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(UnknownFailure(message: 'An unexpected error occurred: $e'));
    }
  }

  @override
  Future<Either<Failure, dynamic>> uploadFile(
    String url, {
    required Map<String, dynamic> formData,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.post(
        url,
        data: FormData.fromMap(formData),
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return Right(_wrapBody(response.data));
    } on DioException catch (e) {
      log(e.toString());
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(UnknownFailure(message: 'An unexpected error occurred: $e'));
    }
  }

  @override
  void addInterceptor(Interceptor interceptor) {
    _dio.interceptors.add(interceptor);
  }

  /// Server may return the body as a JSON string (Dio already JSON-decoded)
  /// or as a raw String we need to decode. Either way we hand callers back
  /// the parsed value — Map, List, primitive, whatever the endpoint returns.
  dynamic _wrapBody(dynamic raw) {
    if (raw is String) {
      try {
        return jsonDecode(raw);
      } catch (_) {
        return raw;
      }
    }
    return raw;
  }

  /// Best-effort decode of an error body. Returns a Map only when the body is
  /// (or decodes to) a JSON object; empty, plain-text, list or malformed
  /// bodies yield null. Status handling never depends on this.
  static Map<String, dynamic>? _decodeErrorBody(dynamic data) {
    try {
      final decoded = data is String
          ? (data.trim().isEmpty ? null : jsonDecode(data))
          : data;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return null;
  }

  static String? _serverMessage(Map<String, dynamic>? body) {
    if (body == null) return null;
    for (final key in const ['message', 'title', 'Message']) {
      final v = body[key];
      if (v is String && v.trim().isNotEmpty) return v;
    }
    return null;
  }

  bool _isPublicEndpoint(RequestOptions request) {
    final path = request.path;
    return publicEndpoints.any((p) => path == p || path.endsWith(p));
  }

  // UI feedback is the presentation layer's job: this method only maps a
  // DioException to a typed Failure (API-014). The previous snackbars here
  // targeted `main.dart`'s top-level `scaffoldMessengerKey`, which is not the
  // key attached to MaterialApp, so they were never displayed anyway.
  Failure _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.cancel:
        return ServerFailure(message: 'تم إلغاء الطلب ');
      case DioExceptionType.connectionTimeout:
        return RequestTimeOutFailure(message: 'انتهت مهلة الاتصال ');
      case DioExceptionType.receiveTimeout:
        return RequestTimeOutFailure(
          message: 'انتهت مهلة الاستقبال في الاتصال ',
        );
      case DioExceptionType.sendTimeout:
        return SendTimeOutFailure(message: 'انتهت مهلة الإرسال في الاتصال ');
      case DioExceptionType.badResponse:
        return _handleBadResponse(error);
      case DioExceptionType.badCertificate:
        return ServerFailure(message: 'تعذر الاتصال ');
      case DioExceptionType.connectionError:
        return NetworkFailure(message: 'تعذر الاتصال ');
      case DioExceptionType.unknown:
        return UnknownFailure(message: 'Unexpected error: ${error.message}');
    }
  }

  /// Status code first, body second (SEC-006 / API-013): a 401 is detected
  /// from the status alone, whatever the body is (empty, JSON, text, null).
  Failure _handleBadResponse(DioException error) {
    final status = error.response?.statusCode;
    final body = _decodeErrorBody(error.response?.data);
    final serverMessage = _serverMessage(body);

    switch (status) {
      case 401:
        if (!_isPublicEndpoint(error.requestOptions)) {
          onUnauthorized?.call(
            requestAuthHeader: error.requestOptions.headers['Authorization']
                ?.toString(),
          );
        }
        return UnauthorizedFailure(message: serverMessage ?? 'غير مصرح لك');
      case 403:
        // Forbidden = insufficient permission, NOT an expired session.
        return ForbiddenFailure(
          message: serverMessage ?? 'ليس لديك صلاحية لتنفيذ هذا الإجراء',
        );
      case 502:
      case 503:
      case 504:
        return ServiceUnavailableFailure(
          message: serverMessage ?? 'الخدمة غير متاحة حالياً',
        );
      case 413:
        return ServerFailure(message: 'File size is too large');
      case 404:
        return ServerFailure(message: serverMessage ?? '404');
      case 407:
        log('APP IS OPENED IN ANOTHER DEVICE');
        return SyncAppFailure(message: 'تم فتح التطبيق في جهاز آخر');
      case 402:
        return PaymentFailure(message: serverMessage ?? error.message ?? '');
      case 409:
        log('VERIFYERROR');
        return VerifyOTPFailure(message: 'خطأ في التحقق من الكود');
    }

    if (body != null && body['result'] is Map) {
      final errors = Map<String, dynamic>.from(body['result'] as Map);
      final messages = <String>[];
      errors.forEach((key, value) {
        if (value is List) {
          messages.addAll(value.map((e) => '$key: $e'));
        } else if (value is String) {
          messages.add('$key: $value');
        }
      });
      if (messages.isNotEmpty) {
        return ValidationFailure(message: messages.first, errors: messages);
      }
    }
    if (body != null && body['errors'] is Map) {
      final messages = <String>[];
      (body['errors'] as Map).forEach((key, value) {
        if (value is List) {
          messages.addAll(value.map((e) => '$key: $e'));
        } else if (value != null) {
          messages.add('$key: $value');
        }
      });
      if (messages.isNotEmpty) {
        return ValidationFailure(message: messages.first, errors: messages);
      }
    }
    if (serverMessage != null) return ServerFailure(message: serverMessage);
    return ServerFailure(message: 'Received invalid status code: $status');
  }
}
