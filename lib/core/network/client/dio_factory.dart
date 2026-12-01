import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/base_url_provider.dart';
import '../config/network_config.dart';
import '../interceptors/auth_interceptor.dart';
import '../interceptors/network_sim_interceptor.dart';
import '../interceptors/redacting_log_interceptor.dart';

abstract final class DioFactory {
  static Dio createApiClient({
    required BaseUrlProvider baseUrlProvider,
    required String? Function() tokenReader,
    bool enableLogging = kDebugMode,
    HttpClientAdapter? adapter,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrlProvider.resolve(),
        receiveDataWhenStatusError: true,
        connectTimeout: NetworkConfig.apiConnectTimeout,
        receiveTimeout: NetworkConfig.apiReceiveTimeout,
        sendTimeout: NetworkConfig.apiSendTimeout,
        headers: Map<String, dynamic>.of(NetworkConfig.apiDefaultHeaders),
      ),
    );
    if (adapter != null) dio.httpClientAdapter = adapter;
    if (NetworkSimInterceptor.enabled) {
      dio.interceptors.add(NetworkSimInterceptor());
      dio.transformer = TimingTransformer();
    }
    dio.interceptors.add(
      AuthInterceptor(
        baseUrlProvider: baseUrlProvider,
        tokenReader: tokenReader,
      ),
    );
    if (enableLogging) dio.interceptors.add(RedactingLogInterceptor());
    return dio;
  }

  static Dio createActivationClient({
    String baseUrl = NetworkConfig.activationBaseUrl,
    bool enableLogging = kDebugMode,
    HttpClientAdapter? adapter,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: NetworkConfig.activationConnectTimeout,
        receiveTimeout: NetworkConfig.activationReceiveTimeout,
        sendTimeout: NetworkConfig.activationSendTimeout,
      ),
    );
    if (adapter != null) dio.httpClientAdapter = adapter;
    if (NetworkSimInterceptor.enabled) {
      dio.interceptors.add(NetworkSimInterceptor());
      dio.transformer = TimingTransformer();
    }
    if (enableLogging) dio.interceptors.add(RedactingLogInterceptor());
    return dio;
  }
}
