import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/http/either.dart';
import '../../../../core/http/failure.dart';
import '../../../core/network/cryptography.dart';
import '../models/activation_model.dart';

const String _activationBaseUrl = 'http://54.39.132.162/CustomerActivationAPI/';
const String _activationEndpoint = 'Device/GetDeviceConfig';
const String _checkActivationEndpoint = 'Device/CheckDeviceActivate';

abstract interface class AuthDataSource {
  Future<Either<Failure, ActivationModel>> getDeviceConfig({
    required String key1,
    required String key2,
    required String key3,
    required String key4,
    required String deviceCode,
    required String deviceWifiMAC,
    required String deviceModel,
    required String deviceName,
  });

  Future<Either<Failure, void>> checkDeviceActivation({
    required String activationCode,
    required String deviceCode,
    required String deviceWifiMAC,
    required String deviceModel,
    required String deviceName,
  });

  Future<Either<Failure, void>> deactivateDevice({
    required String activationCode,
  });
}

/// SEC-015: localized key shown instead of raw server bodies / exceptions.
const String activationServerErrorKey = 'auth.activation_server_error';

class AuthDataSourceImpl implements AuthDataSource {
  // SEC-014: bounded timeouts so a stalled activation server can't hang the
  // splash / activation screens forever.
  final Dio _activationDio = Dio(
    BaseOptions(
      baseUrl: _activationBaseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
    ),
  );

  @override
  Future<Either<Failure, ActivationModel>> getDeviceConfig({
    required String key1,
    required String key2,
    required String key3,
    required String key4,
    required String deviceCode,
    required String deviceWifiMAC,
    required String deviceModel,
    required String deviceName,
  }) async {
    try {
      final bodyMap = {
        'activationCode': '$key1-$key2-$key3-$key4',
        'deviceCode': deviceCode,
        'deviceTypeID': 1,
        'deviceWifiMAC': deviceWifiMAC,
        'deviceModel': deviceModel,
        'deviceName': deviceName,
        'deviceIMEI': deviceName,
        'deviceToken': 'DeviceToken',
      };
      final body = json.encode(bodyMap);
      _debugLog('[Activation] >>> request body (plain): $body');
      final signed = signRequest(body);
      _debugLog('[Activation] >>> signed headers: ${signed.toMap()}');

      final response = await _activationDio.post(
        _activationEndpoint,
        data: body,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': '*/*',
            ...signed.toMap(),
          },
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
        ),
      );

      _debugLog('[Activation] <<< status: ${response.statusCode}');
      _debugLog('[Activation] <<< response headers: ${response.headers.map}');
      _debugLog('[Activation] <<< response body: ${response.data}');
      if (response.statusCode != 200) {
        // SEC-015: never surface the raw server body in the UI.
        return Left(ServerFailure(message: activationServerErrorKey));
      }

      if (response.statusCode == 200) {
        // SEC-016: the activation code is saved by ActivationBloc only after
        // a valid configuration was decrypted and parsed (not on any 200).

        final raw = response.data?.toString().trim() ?? '';
        _debugLog('[Activation] raw encrypted response: $raw');
        if (raw.isEmpty ||
            raw.contains('No Configuration was found for this Serial.')) {
          return Left(ServerFailure(message: 'no_configuration_found'));
        }

        // Backend returns the encrypted payload either as a bare base64 string
        // or wrapped in quotes. Strip surrounding quotes if present.
        final cipher = raw.startsWith('"') && raw.endsWith('"')
            ? raw.substring(1, raw.length - 1)
            : raw;

        final decrypted = await decryptAesGcm(cipher);
        _debugLog('[Activation] decrypted response received');
        final dynamic parsed = json.decode(decrypted);

        Map<String, dynamic>? configJson;
        if (parsed is List && parsed.isNotEmpty) {
          configJson = Map<String, dynamic>.from(parsed.first);
        } else if (parsed is Map) {
          configJson = Map<String, dynamic>.from(parsed);
        }

        if (configJson == null) {
          return Left(ServerFailure(message: 'no_configuration_found'));
        }
        return Right(ActivationModel.fromJson(configJson));
      }
      return Left(ServerFailure(message: 'server_error'));
    } on DioException catch (e, st) {
      _debugLog('[Activation] !!! DioException type: ${e.type}');
      _debugLog('[Activation] !!! DioException message: ${e.message}');
      _debugLog(
        '[Activation] !!! DioException status: ${e.response?.statusCode}',
      );
      _debugLog(
        '[Activation] !!! DioException response headers: ${e.response?.headers.map}',
      );
      _debugLog(
        '[Activation] !!! DioException response body: ${e.response?.data}',
      );
      _debugLog(
        '[Activation] !!! DioException request data: ${e.requestOptions.data}',
      );
      _debugLog(
        '[Activation] !!! DioException request headers: ${e.requestOptions.headers}',
      );
      _debugLog('[Activation] !!! DioException stacktrace: $st');
      return Left(ServerFailure(message: activationServerErrorKey));
    } catch (e, st) {
      _debugLog('[Activation] !!! unexpected error: $e');
      _debugLog('[Activation] !!! stacktrace: $st');
      return Left(ServerFailure(message: activationServerErrorKey));
    }
  }

  @override
  Future<Either<Failure, void>> checkDeviceActivation({
    required String activationCode,
    required String deviceCode,
    required String deviceWifiMAC,
    required String deviceModel,
    required String deviceName,
  }) async {
    try {
      final bodyMap = {
        'activationCode': activationCode,
        'deviceCode': deviceCode,
        'deviceTypeID': 1,
        'deviceWifiMAC': deviceWifiMAC,
        'deviceModel': deviceModel,
        'deviceName': deviceName,
        'deviceIMEI': deviceName,
        'deviceToken': 'DeviceToken',
      };

      final body = json.encode(bodyMap);
      final signed = signRequest(body);

      final response = await _activationDio.post(
        _checkActivationEndpoint,
        data: body,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': '*/*',
            ...signed.toMap(),
          },
        ),
      );

      if (response.statusCode == 200) {
        final raw = response.data;

        final Map<String, dynamic> data = raw is Map
            ? Map<String, dynamic>.from(raw)
            : Map<String, dynamic>.from(json.decode(raw.toString()));

        final isSuccess = data['isSuccess'] == true;
        final value = data['value'] == true;

        if (isSuccess && value) {
          return const Right(null);
        }

        return Left(ServerFailure(message: 'device_deactivated'));
      }

      return Left(ServerFailure(message: 'server_error'));
    } on DioException catch (e) {
      _debugLog('========== ACTIVATION ERROR ==========');
      _debugLog('Status Code: ${e.response?.statusCode}');
      _debugLog('Response Data: ${e.response?.data}');
      _debugLog('Response Headers: ${e.response?.headers}');
      _debugLog('Dio Message: ${e.message}');
      _debugLog('======================================');

      if (e.response?.statusCode == 400 || e.response?.statusCode == 403) {
        return Left(ServerFailure(message: 'device_deactivated'));
      }

      return Left(ServerFailure(message: e.message ?? 'server_error'));
    }
  }

  @override
  Future<Either<Failure, void>> deactivateDevice({
    required String activationCode,
  }) async {
    try {
      final signed = signRequest('');

      final response = await _activationDio.get(
        'Device/DeviceDeactivate',
        queryParameters: {'activationCode': activationCode},
        options: Options(headers: {'Accept': '*/*', ...signed.toMap()}),
      );
      if (response.statusCode == 200) return const Right(null);
      return Left(ServerFailure(message: 'deactivation_error'));
    } catch (e) {
      return Left(ServerFailure(message: 'deactivation_error'));
    }
  }
}

/// SEC-004: activation/config diagnostics only in debug builds (debugPrint
/// is not stripped from release builds and would leak codes/config to logcat).
void _debugLog(String? message) {
  if (kDebugMode) debugPrint(message);
}
