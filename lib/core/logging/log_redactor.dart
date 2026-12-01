import 'safe_log.dart';

abstract final class LogRedactor {
  static const String mask = '***';

  static const List<String> _sensitiveFragments = [
    'password',
    'passwd',
    'pwd',
    'secret',
    'token',
    'authorization',
    'apikey',
    'privatekey',
    'publickey',
    'clientkey',
    'signature',
    'cookie',
    'activationcode',
    'cardnumber',
    'iban',
    'username',
    'mobile',
    'phone',
    'email',
    'nationalid',
    'address',
  ];

  static const Set<String> _sensitiveExact = {'pwd', 'otp', 'pin', 'cvv'};

  static bool isSensitiveKey(String key) {
    final k = key.toLowerCase().replaceAll(RegExp(r'[_\-\s]'), '');
    return _sensitiveExact.contains(k) || _sensitiveFragments.any(k.contains);
  }

  static Map<String, Object?> headers(Map<String, dynamic> headers) => {
    for (final e in headers.entries)
      e.key: isSensitiveKey(e.key) ? mask : e.value,
  };

  static Object? value(Object? data, {int depth = 0}) {
    if (depth > 8) return '…';
    if (data is Map) {
      return {
        for (final e in data.entries)
          '${e.key}': isSensitiveKey('${e.key}')
              ? mask
              : value(e.value, depth: depth + 1),
      };
    }
    if (data is List) {
      const maxItems = 20;
      final items = [
        for (final item in data.take(maxItems)) value(item, depth: depth + 1),
      ];
      if (data.length > maxItems) items.add('… +${data.length - maxItems}');
      return items;
    }
    if (data is String) return SafeLog.redact(data, maxLength: 500);
    return data;
  }

  static String uri(Uri uri) {
    if (uri.queryParameters.isEmpty) return uri.toString();
    return uri
        .replace(
          queryParameters: {
            for (final e in uri.queryParameters.entries)
              e.key: isSensitiveKey(e.key) ? mask : e.value,
          },
        )
        .toString();
  }
}
