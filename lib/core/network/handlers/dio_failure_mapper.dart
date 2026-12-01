import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../errors/failure.dart';

abstract final class DioFailureMapper {
  static String _t(String key, String arabicFallback) {
    final full = 'network_errors.$key';
    try {
      final s = full.tr();
      return s == full ? arabicFallback : s;
    } catch (_) {
      return arabicFallback;
    }
  }

  static String unexpectedMessage() =>
      _t('unexpected', 'حدث خطأ غير متوقع. حاول مرة أخرى.');

  static Failure map(DioException error) {
    switch (error.type) {
      case DioExceptionType.cancel:
        return RequestCancelledFailure(
          message: _t('cancelled', 'تم إلغاء الطلب'),
        );
      case DioExceptionType.connectionTimeout:
        return RequestTimeOutFailure(
          message: _t('connect_timeout', 'انتهت مهلة الاتصال'),
        );
      case DioExceptionType.receiveTimeout:
        return ResponseTimeOutFailure(
          message: _t('receive_timeout', 'انتهت مهلة الاستقبال في الاتصال'),
        );
      case DioExceptionType.sendTimeout:
        return SendTimeOutFailure(
          message: _t('send_timeout', 'انتهت مهلة الإرسال في الاتصال'),
        );
      case DioExceptionType.badResponse:
        return _badResponse(error);
      case DioExceptionType.badCertificate:
        return ServerFailure(message: _t('connection_failed', 'تعذر الاتصال'));
      case DioExceptionType.connectionError:
        final message = _t('connection_failed', 'تعذر الاتصال');
        return neverSent(error)
            ? NetworkFailure(message: message)
            : ConnectionLostFailure(message: message);
      case DioExceptionType.unknown:
        return UnknownFailure(message: unexpectedMessage());
    }
  }

  static const List<String> _notSentSignatures = [
    'failed host lookup',
    'network is unreachable',
    'connection refused',
    'no route to host',
    'no address associated',
    'net_sim: connection dropped',
  ];

  static bool neverSent(DioException error) {
    final text = '${error.error ?? ''} ${error.message ?? ''}'.toLowerCase();
    return _notSentSignatures.any(text.contains);
  }

  static Failure _badResponse(DioException error) {
    final status = error.response?.statusCode;
    final body = decodeErrorBody(error.response?.data);
    final serverMessage = serverMessageOf(body);

    switch (status) {
      case 401:
        return UnauthorizedFailure(
          message: serverMessage ?? _t('unauthorized', 'غير مصرح لك'),
        );
      case 403:
        return ForbiddenFailure(
          message:
              serverMessage ??
              _t('forbidden', 'ليس لديك صلاحية لتنفيذ هذا الإجراء'),
        );
      case 502:
      case 503:
      case 504:
        return ServiceUnavailableFailure(
          message:
              serverMessage ?? _t('unavailable', 'الخدمة غير متاحة حالياً'),
        );
      case 413:
        return ServerFailure(
          message: _t('file_too_large', 'حجم الملف كبير جداً'),
        );
      case 404:
        return ServerFailure(
          message: serverMessage ?? _t('not_found', 'العنصر المطلوب غير موجود'),
        );
      case 407:
        return SyncAppFailure(
          message: _t('opened_elsewhere', 'تم فتح التطبيق في جهاز آخر'),
        );
      case 402:
        return PaymentFailure(message: serverMessage ?? error.message ?? '');
      case 409:
        return VerifyOTPFailure(
          message: _t('code_verification', 'خطأ في التحقق من الكود'),
        );
    }

    final validation =
        _validationMessages(body?['result'], scalarsMustBeStrings: true) ??
        _validationMessages(body?['errors']);
    if (validation != null) {
      return ValidationFailure(message: validation.first, errors: validation);
    }
    if (serverMessage != null) return ServerFailure(message: serverMessage);
    return ServerFailure(
      message: _t(
        'server_error',
        'خطأ من الخادم (رمز {status})',
      ).replaceAll('{status}', '${status ?? '-'}'),
    );
  }

  static List<String>? _validationMessages(
    Object? errors, {
    bool scalarsMustBeStrings = false,
  }) {
    if (errors is! Map) return null;
    final messages = <String>[];
    errors.forEach((key, value) {
      if (value is List) {
        messages.addAll(value.map((e) => '$key: $e'));
      } else if (scalarsMustBeStrings ? value is String : value != null) {
        messages.add('$key: $value');
      }
    });
    return messages.isEmpty ? null : messages;
  }

  static Map<String, dynamic>? decodeErrorBody(dynamic data) {
    try {
      final decoded = data is String
          ? (data.trim().isEmpty ? null : jsonDecode(data))
          : data;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return null;
  }

  static String? serverMessageOf(Map<String, dynamic>? body) {
    if (body == null) return null;
    for (final key in const ['message', 'title', 'Message']) {
      final v = body[key];
      if (v is String && v.trim().isNotEmpty) return v;
    }
    return null;
  }
}
