import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'api_consumer.dart';
import '../../errors/either.dart';
import '../../errors/failure.dart';
import '../../logging/app_logger.dart';
import '../handlers/dio_failure_mapper.dart';
import '../../models/pagination_params.dart';

part 'generic_response_decoders.dart';

class GenericDataSource {
  final ApiConsumer _apiConsumer;

  GenericDataSource(this._apiConsumer);

  Future<Either<Failure, List<T>>> fetchData<T>({
    required String endpoint,
    PaginationParams? paginationParams,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    final result = await _apiConsumer.get(
      endpoint,
      queryParameters: cleanQuery({
        if (paginationParams != null) ...paginationParams.toJson(),
        if (queryParameters != null) ...queryParameters,
      }),
      headers: headers,
    );
    return result.fold((left) => Left(left), (right) {
      try {
        final list = _asList(right);
        final items = list
            .whereType<Map>()
            .map((e) => fromJson(Map<String, dynamic>.from(e)))
            .toList();
        return Right(items);
      } catch (e) {
        loggerError('[$endpoint] parse failed: ${e.runtimeType}');
        return Left(
          ParsingFailure(message: DioFailureMapper.unexpectedMessage()),
        );
      }
    });
  }

  Future<Either<Failure, T>> fetchResult<T>({
    required String endpoint,
    PaginationParams? params,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    final result = await _apiConsumer.get(
      endpoint,
      queryParameters: cleanQuery({
        if (params != null) ...params.toJson(),
        if (queryParameters != null) ...queryParameters,
      }),
      headers: headers,
    );
    return result.fold((left) => Left(left), (right) {
      try {
        if (T == String) {
          return Right(right is String ? right as T : jsonEncode(right) as T);
        }
        if (right is! Map) {
          loggerError('[$endpoint] unexpected response shape');
          return Left(
            ParsingFailure(message: DioFailureMapper.unexpectedMessage()),
          );
        }
        return Right(fromJson!(Map<String, dynamic>.from(right)));
      } catch (e) {
        loggerError('[$endpoint] parse failed: ${e.runtimeType}');
        return Left(
          ParsingFailure(message: DioFailureMapper.unexpectedMessage()),
        );
      }
    });
  }

  Future<Either<Failure, T>> postData<T>({
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(Map<String, dynamic>)? fromJson,
    T Function(List<dynamic>)? fromJsonList,
    T Function(List<dynamic>? list, Map<String, dynamic>? map)?
    fromJsonListOrMap,
  }) async {
    final result = await _apiConsumer.post(
      endpoint,
      data: data,
      queryParameters: queryParameters,
      headers: headers,
    );
    return result.fold(
      (left) => Left(left),
      (right) => _decodePost<T>(
        right,
        fromJson: fromJson,
        fromJsonList: fromJsonList,
        fromJsonListOrMap: fromJsonListOrMap,
      ),
    );
  }

  Future<Either<Failure, T>> postFormData<T>({
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    final processedData = _processFormData(data ?? {});

    final result = await _apiConsumer.uploadFile(
      endpoint,
      formData: await processedData,
      queryParameters: queryParameters,
      options: Options(headers: headers),
    );
    return result.fold(
      (left) => Left(left),
      (right) => _decodeMutation<T>(right, intKey: 'result'),
    );
  }

  Future<Either<Failure, T>> deleteData<T>({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    final result = await _apiConsumer.delete(
      endpoint,
      queryParameters: queryParameters,
      headers: headers,
    );
    return result.fold(
      (left) => Left(left),
      (right) => _decodeMutation<T>(right, intKey: 'id'),
    );
  }

  Future<Either<Failure, T>> patchData<T>({
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    final result = await _apiConsumer.patch(
      endpoint,
      data: data,
      queryParameters: queryParameters,
      headers: headers,
    );
    return result.fold(
      (left) => Left(left),
      (right) => _decodeMutation<T>(right, intKey: 'id'),
    );
  }

  Future<Either<Failure, T>> updateData<T>({
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    final result = await _apiConsumer.put(
      endpoint,
      data: data,
      queryParameters: queryParameters,
      headers: headers,
    );
    return result.fold(
      (left) => Left(left),
      (right) => _decodeGuarded<T>(() {
        if (T == Null) return Right(null as T);
        if (T == int) {
          return Right(((right is Map ? right['id'] : null) ?? 0) as T);
        }
        if (T == String) {
          if (right == null) return Right("" as T);
          if (right is String) return Right(right as T);
          return Right(jsonEncode(right) as T);
        }
        return Right(null as T);
      }),
    );
  }

  Future<Either<Failure, T>> head<T>({
    required String endpoint,
    required int id,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
  }) async {
    final result = await _apiConsumer.head(
      endpoint,
      queryParameters: queryParameters,
      headers: headers,
    );
    return result.fold(
      (left) => Left(left),
      (right) => _decodeMutation<T>(right),
    );
  }

  List<dynamic> _asList(dynamic raw) {
    if (raw == null || (raw is String && raw.trim().isEmpty)) return const [];
    if (raw is List) return raw;
    if (raw is Map) {
      for (final key in const ['data', 'result']) {
        if (!raw.containsKey(key)) continue;
        final value = raw[key];
        if (value is List) return value;
        if (value == null) return const [];
      }
    }
    throw const FormatException('Unexpected list response shape');
  }

  static Map<String, dynamic> cleanQuery(Map<String, dynamic> query) =>
      query..removeWhere((key, value) => value == null || value == '');
}
