import 'dart:convert';
import 'package:dio/dio.dart';

import '../../../../core/errors/either.dart';
import '../../../../core/errors/failure.dart';

const String activationServerErrorKey = 'auth.activation_server_error';
const String activationRejectedKey = 'auth.activation_rejected';
const String deviceAlreadyActivatedKey = 'auth.device_already_activated';
const String noConfigurationFoundKey = 'auth.no_configuration_found';
const String deviceDeactivatedKey = 'device_deactivated';

const Map<String, String> _knownActivationErrors = {
  'device already activated': deviceAlreadyActivatedKey,
};

String _normaliseBackendError(String text) =>
    text.trim().toLowerCase().replaceAll(RegExp(r'[\s.!]+$'), '');

String activationErrorKeyFor(Object? backendError) {
  if (backendError is! String || backendError.trim().isEmpty) {
    return activationRejectedKey;
  }
  return _knownActivationErrors[_normaliseBackendError(backendError)] ??
      activationRejectedKey;
}

String? activationEnvelopeErrorKey(Object? raw) {
  Object? decoded = raw;
  if (raw is String) {
    try {
      decoded = json.decode(raw);
    } on FormatException {
      return null;
    }
  }
  if (decoded is! Map || decoded['isSuccess'] != false) return null;
  return activationErrorKeyFor(decoded['error'] ?? decoded['message']);
}

bool isDeactivationStatus(int? statusCode) =>
    statusCode == 403 || statusCode == 410;

Either<Failure, void> classifyDeviceCheckBody(Object? raw) {
  Object? decoded = raw;
  if (raw is String) {
    try {
      decoded = json.decode(raw);
    } on FormatException {
      return Left(ServerFailure(message: activationServerErrorKey));
    }
  }
  if (decoded is! Map) {
    return Left(ServerFailure(message: activationServerErrorKey));
  }
  if (decoded['isSuccess'] != true) {
    return Left(ServerFailure(message: activationServerErrorKey));
  }
  final value = decoded['value'];
  if (value == true) return const Right(null);
  if (value == false) {
    return Left(ServerFailure(message: deviceDeactivatedKey));
  }
  return Left(ServerFailure(message: activationServerErrorKey));
}

const String deactivationFailedKey = 'settings.deactivation_failed';
const String deactivationNetworkErrorKey =
    'settings.deactivation_network_error';

Either<Failure, void> classifyDeactivationBody(Object? raw) {
  Object? decoded = raw;
  if (raw is String) {
    final text = raw.trim();
    if (text.isEmpty) return const Right(null);
    try {
      decoded = json.decode(text);
    } on FormatException {
      return const Right(null);
    }
  }
  if (decoded == false) {
    return Left(ServerFailure(message: deactivationFailedKey));
  }
  if (decoded is Map &&
      (decoded['isSuccess'] == false || decoded['value'] == false)) {
    return Left(ServerFailure(message: deactivationFailedKey));
  }
  return const Right(null);
}

bool isNetworkDioError(DioExceptionType type) =>
    type == DioExceptionType.connectionError ||
    type == DioExceptionType.connectionTimeout ||
    type == DioExceptionType.sendTimeout ||
    type == DioExceptionType.receiveTimeout;
