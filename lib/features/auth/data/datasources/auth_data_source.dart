import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/errors/either.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/logging/safe_log.dart';
import '../../../../core/network/client/dio_factory.dart';
import '../../../../core/network/cryptography.dart';
import '../models/activation_model.dart';
import 'device_check_classifier.dart';

export 'device_check_classifier.dart'
    show
        activationServerErrorKey,
        activationRejectedKey,
        deviceAlreadyActivatedKey,
        deviceDeactivatedKey,
        deactivationFailedKey,
        deactivationNetworkErrorKey,
        noConfigurationFoundKey;

const String _activationEndpoint = 'Device/GetDeviceConfig';
const String _checkActivationEndpoint = 'Device/CheckDeviceActivate';
const String _deactivateEndpoint = 'Device/DeviceDeactivate';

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

class AuthDataSourceImpl implements AuthDataSource {
  AuthDataSourceImpl({Dio? dio})
    : _activationDio = dio ?? DioFactory.createActivationClient();

  final Dio _activationDio;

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
      final signed = signRequest(body);

      SafeLog.info('Activation', 'sending POST $_activationEndpoint');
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

      SafeLog.info(
        'Activation',
        'response from $_activationEndpoint: status ${response.statusCode}',
      );
      final raw = response.data?.toString().trim() ?? '';

      final envelopeError = activationEnvelopeErrorKey(raw);
      if (envelopeError != null) {
        SafeLog.info('Activation', 'server rejected activation');
        return Left(ServerFailure(message: envelopeError));
      }

      if (response.statusCode != 200) {
        return Left(ServerFailure(message: activationServerErrorKey));
      }

      if (raw.isEmpty ||
          raw.contains('No Configuration was found for this Serial.')) {
        SafeLog.info('Activation', 'server returned no configuration');
        return Left(ServerFailure(message: noConfigurationFoundKey));
      }

      final cipher = raw.length >= 2 && raw.startsWith('"') && raw.endsWith('"')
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
        return Left(ServerFailure(message: noConfigurationFoundKey));
      }
      return Right(ActivationModel.fromJson(configJson));
    } on DioException catch (e) {
      SafeLog.info(
        'Activation',
        'request failed: ${e.type} (status ${e.response?.statusCode})',
      );
      return Left(ServerFailure(message: activationServerErrorKey));
    } catch (e) {
      SafeLog.info('Activation', 'config rejected: ${e.runtimeType}');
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

      if (response.statusCode != 200) {
        return Left(ServerFailure(message: activationServerErrorKey));
      }
      return classifyDeviceCheckBody(response.data);
    } on DioException catch (e) {
      _debugLog(
        '[Activation] device check failed: ${e.type} '
        '(status ${e.response?.statusCode})',
      );
      if (isDeactivationStatus(e.response?.statusCode)) {
        return Left(ServerFailure(message: deviceDeactivatedKey));
      }
      return Left(ServerFailure(message: activationServerErrorKey));
    } catch (e) {
      _debugLog('[Activation] device check rejected: ${e.runtimeType}');
      return Left(ServerFailure(message: activationServerErrorKey));
    }
  }

  @override
  Future<Either<Failure, void>> deactivateDevice({
    required String activationCode,
  }) async {
    try {
      final signed = signRequest('');

      final response = await _activationDio.get(
        _deactivateEndpoint,
        queryParameters: {'activationCode': activationCode},
        options: Options(
          headers: {'Accept': '*/*', ...signed.toMap()},
          responseType: ResponseType.plain,
        ),
      );
      SafeLog.info(
        'Activation',
        'response from $_deactivateEndpoint: status ${response.statusCode}',
      );
      if (response.statusCode != 200) {
        return Left(ServerFailure(message: deactivationFailedKey));
      }
      return classifyDeactivationBody(response.data);
    } on DioException catch (e) {
      SafeLog.info(
        'Activation',
        'deactivation failed: ${e.type} (status ${e.response?.statusCode})',
      );
      return Left(
        ServerFailure(
          message: isNetworkDioError(e.type)
              ? deactivationNetworkErrorKey
              : deactivationFailedKey,
        ),
      );
    } catch (e) {
      SafeLog.info('Activation', 'deactivation rejected: ${e.runtimeType}');
      return Left(ServerFailure(message: deactivationFailedKey));
    }
  }
}

void _debugLog(String? message) {
  if (kDebugMode) debugPrint(message);
}
