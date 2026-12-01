part of 'generic_data_source.dart';

Either<Failure, T> _decodeGuarded<T>(
  Either<Failure, T> Function() decode, {
  bool passFailures = false,
}) {
  try {
    return decode();
  } catch (e) {
    if (passFailures && e is Failure) return Left(e);
    loggerError('response decode failed: ${e.runtimeType}');
    return Left(ParsingFailure(message: DioFailureMapper.unexpectedMessage()));
  }
}

Either<Failure, T> _decodeMutation<T>(dynamic right, {String? intKey}) =>
    _decodeGuarded(() {
      if (T == Null) return Right(null as T);
      if (intKey != null && T == int) {
        return Right(((right is Map ? right[intKey] : null) ?? 0) as T);
      }
      if (T == String) {
        return Right(
          ((right is Map ? right['redirect_url'] : null) ?? "") as T,
        );
      }
      return Right(null as T);
    });

Either<Failure, T> _decodePost<T>(
  dynamic right, {
  T Function(Map<String, dynamic>)? fromJson,
  T Function(List<dynamic>)? fromJsonList,
  T Function(List<dynamic>? list, Map<String, dynamic>? map)? fromJsonListOrMap,
}) => _decodeGuarded(passFailures: true, () {
  if (T == Null) return Right(null as T);

  if (T == String) {
    if (right is Map<String, dynamic>) {
      final hasInvoiceId =
          right['invoiceID'] != null || right['InvoiceID'] != null;
      if (!hasInvoiceId && right['message'] is String) {
        return Left(ServerFailure(message: right['message'] as String));
      }
    }
    if (right is String) return Right(right as T);
    return Right(jsonEncode(right) as T);
  }

  if (T == int) {
    if (right is Map<String, dynamic>) {
      return Right((right['result'] ?? 0) as T);
    }
    return Right((right is int ? right : 0) as T);
  }

  if (fromJsonListOrMap != null) {
    if (right is List<dynamic>) return Right(fromJsonListOrMap(right, null));
    if (right is Map<String, dynamic>) {
      return Right(fromJsonListOrMap(null, right));
    }
    return Left(
      ParsingFailure(
        message:
            'Expected List or Map response but received '
            '${right.runtimeType}',
      ),
    );
  }

  if (fromJson != null) {
    if (right is! Map<String, dynamic>) {
      return Left(
        ParsingFailure(
          message: 'Expected Map response but received ${right.runtimeType}',
        ),
      );
    }
    return Right(fromJson(right));
  }

  if (fromJsonList != null) {
    if (right is! List<dynamic>) {
      return Left(
        ParsingFailure(
          message: 'Expected List response but received ${right.runtimeType}',
        ),
      );
    }
    return Right(fromJsonList(right));
  }

  return Right(right as T);
});

Future<Map<String, dynamic>> _processFormData(Map<String, dynamic> data) async {
  final processed = <String, dynamic>{};

  Future<MultipartFile> multipart(File file) =>
      MultipartFile.fromFile(file.path, filename: file.path.split('/').last);

  for (final entry in data.entries) {
    final key = entry.key;
    final value = entry.value;

    if (value is File) {
      processed[key] = await multipart(value);
    } else if (value is List) {
      processed.remove(key);
      for (int i = 0; i < value.length; i++) {
        final item = value[i];
        processed['$key[$i]'] = item is File ? await multipart(item) : item;
      }
    } else if (value is Map) {
      try {
        final stringMap = Map<String, dynamic>.from(value);
        processed[key] = await _processFormData(stringMap);
      } catch (e) {
        final convertedMap = <String, dynamic>{};
        value.forEach((k, v) => convertedMap[k.toString()] = v);
        processed[key] = await _processFormData(convertedMap);
      }
    } else {
      processed[key] = value;
    }
  }

  return processed;
}
