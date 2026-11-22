import '../../domain/assistant_ui_result.dart';

/// Small shared helpers for tool result → card mappers.
class ToolCards {
  const ToolCards._();

  /// A list of maps from a tool result field (empty when absent).
  static List<Map<String, Object?>> maps(Object? v) => v is List
      ? [
          for (final e in v)
            if (e is Map) Map<String, Object?>.from(e),
        ]
      : const [];

  /// Quantities without a pointless ".0".
  static String qty(Object? v) {
    if (v is num) {
      return v == v.roundToDouble()
          ? v.toInt().toString()
          : v.toStringAsFixed(2);
    }
    return '${v ?? ''}';
  }

  /// Stock badge colour: ≤ 5 red, ≤ 10 amber, otherwise green. The API has no
  /// per-item minimum level, so fixed thresholds are used.
  static ResultTone stockTone(Object? v) {
    final n = v is num ? v : num.tryParse('$v') ?? 0;
    if (n <= 5) return ResultTone.danger;
    if (n <= 10) return ResultTone.warning;
    return ResultTone.success;
  }

  /// Red for a negative formatted amount, green otherwise.
  static ResultTone signTone(Object? formatted) =>
      '$formatted'.trimLeft().startsWith('-')
      ? ResultTone.danger
      : ResultTone.success;
}
