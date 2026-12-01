part of 'api_consumer.dart';

final class BaseApiConsumer implements ApiConsumer {
  final Dio _dio;
  final int maxRetries;
  final Duration retryDelay;

  final UnauthorizedHandler? onUnauthorized;

  final Set<String> publicEndpoints;

  BaseApiConsumer({
    required Dio dio,
    this.maxRetries = NetworkConfig.maxRetries,
    this.retryDelay = NetworkConfig.retryDelay,
    this.onUnauthorized,
    this.publicEndpoints = const {},
  }) : _dio = dio,
       _responses = ApiResponseHandler(
         onUnauthorized: onUnauthorized,
         publicEndpoints: publicEndpoints,
       );

  final ApiResponseHandler _responses;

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
        logger("API failed, retrying attempt #${retryCount + 1}");
        await Future.delayed(retryDelay);
        return retryApiCall(apiCall, retryCount: retryCount + 1);
      } else {
        loggerWarn(
          "API failed after ${retryCount + 1} attempt(s): ${failure.runtimeType}",
        );
        return Left(failure);
      }
    }, (success) => Right(success));
  }

  Future<Either<Failure, T>> _send<T>(
    Future<T> Function() request, {
    String logPrefix = '',
  }) async {
    try {
      return Right(await request());
    } on DioException catch (e) {
      loggerWarn("$logPrefix${e.type} ${e.response?.statusCode ?? ''}");
      return Left(_responses.handleDioError(e));
    } catch (e) {
      loggerError("$logPrefix${e.runtimeType}");
      return Left(
        UnknownFailure(message: DioFailureMapper.unexpectedMessage()),
      );
    }
  }

  Future<Either<Failure, dynamic>> _body(
    Future<Response<dynamic>> Function() request, {
    String logPrefix = '',
  }) => _send(
    () async => _responses.decodeBody((await request()).data),
    logPrefix: logPrefix,
  );

  @override
  Future<Either<Failure, dynamic>> get(
    String url, {
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? data,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    return await retryApiCall(
      () => _body(
        () => _dio.get(
          url,
          queryParameters: queryParameters,
          options: Options(headers: headers),
          cancelToken: cancelToken,
          data: data,
          onReceiveProgress: onReceiveProgress,
        ),
      ),
    );
  }

  @override
  Future<Either<Failure, dynamic>> head(
    String url, {
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) => _body(
    () => _dio.head(
      url,
      queryParameters: queryParameters,
      options: Options(headers: headers),
      cancelToken: cancelToken,
    ),
  );

  @override
  Future<Either<Failure, dynamic>> patch(
    String url, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) => _body(
    () => _dio.patch(
      url,
      queryParameters: queryParameters,
      options: Options(headers: headers),
      cancelToken: cancelToken,
      data: data,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    ),
  );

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
  }) => _body(
    () => _dio.post(
      url,
      queryParameters: queryParameters,
      options: Options(headers: headers),
      data: formData ?? data,
      onSendProgress: onSendProgress,
      cancelToken: cancelToken,
      onReceiveProgress: onReceiveProgress,
    ),
    logPrefix: 'left ',
  );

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
  }) => _body(
    () => _dio.put(
      url,
      queryParameters: queryParameters,
      options: Options(headers: headers),
      cancelToken: cancelToken,
      data: formData && data is Map<String, dynamic>
          ? FormData.fromMap(data)
          : data,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    ),
  );

  @override
  Future<Either<Failure, dynamic>> delete(
    String url, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) => _body(
    () => _dio.delete(
      url,
      queryParameters: queryParameters,
      data: data,
      options: Options(headers: headers),
      cancelToken: cancelToken,
    ),
  );

  @override
  Future<Either<Failure, String>> downloadFile({
    required String url,
    required String savePath,
    ProgressCallback? onReceiveProgress,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) => _send(() async {
    await _dio.download(
      url,
      savePath,
      onReceiveProgress: onReceiveProgress,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
    return savePath;
  });

  @override
  Future<Either<Failure, dynamic>> uploadFile(
    String url, {
    required Map<String, dynamic> formData,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) => _body(
    () => _dio.post(
      url,
      data: FormData.fromMap(formData),
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    ),
  );

  @override
  void addInterceptor(Interceptor interceptor) {
    _dio.interceptors.add(interceptor);
  }
}
