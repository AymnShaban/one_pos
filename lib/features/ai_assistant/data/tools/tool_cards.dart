import '../models/assistant_ui_result.dart';

class ToolCards {
  const ToolCards._();

  static List<Map<String, Object?>> maps(Object? v) => v is List
      ? [
          for (final e in v)
            if (e is Map) Map<String, Object?>.from(e),
        ]
      : const [];

  static String qty(Object? v) {
    if (v is num) {
      return v == v.roundToDouble()
          ? v.toInt().toString()
          : v.toStringAsFixed(2);
    }
    return '${v ?? ''}';
  }

  static ResultTone stockTone(Object? v) {
    final n = v is num ? v : num.tryParse('$v') ?? 0;
    if (n <= 5) return ResultTone.danger;
    if (n <= 10) return ResultTone.warning;
    return ResultTone.success;
  }

  static ResultTone signTone(Object? formatted) =>
      '$formatted'.trimLeft().startsWith('-')
      ? ResultTone.danger
      : ResultTone.success;
}
