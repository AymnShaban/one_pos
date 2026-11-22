import 'assistant_tool.dart';

/// Validates model-produced tool arguments against the tool's JSON schema.
///
/// Genkit only *parses* tool input — it does not validate it against the
/// schema (genkit 1.0.2 `core/action.dart`) — and model output is untrusted,
/// so the executor validates here. Supported subset (all the catalog uses):
/// `type` object/string/integer/number/boolean, `properties`, `required`,
/// `additionalProperties: false`, `enum`, `minimum`/`maximum`,
/// `minLength`/`maxLength`, `pattern`, `default`.
///
/// Returns a NEW map with defaults applied and integers normalized.
class ToolArgsValidator {
  const ToolArgsValidator._();

  static Map<String, Object?> validate(
    Map<String, Object?> schema,
    Object? raw,
  ) {
    final input = raw == null
        ? <String, Object?>{}
        : raw is Map
        ? Map<String, Object?>.from(raw)
        : throw const ToolError(
            ToolErrorCode.invalidArguments,
            detail: 'arguments must be an object',
          );

    final props =
        (schema['properties'] as Map?)?.cast<String, Object?>() ??
        const <String, Object?>{};
    final required = (schema['required'] as List?)?.cast<String>() ?? const [];

    if (schema['additionalProperties'] == false) {
      for (final k in input.keys) {
        if (!props.containsKey(k)) {
          throw ToolError(
            ToolErrorCode.invalidArguments,
            detail: 'unknown argument "$k"',
          );
        }
      }
    }

    final out = <String, Object?>{};
    final missing = <String>[];
    for (final entry in props.entries) {
      final key = entry.key;
      final spec = (entry.value as Map).cast<String, Object?>();
      final value = input[key];
      if (value == null ||
          (value is String && value.trim().isEmpty) ||
          (value is List && value.isEmpty)) {
        if (spec.containsKey('default')) {
          out[key] = spec['default'];
          continue;
        }
        if (required.contains(key)) missing.add(key);
        continue;
      }
      out[key] = _check(key, spec, value);
    }
    // ALL missing required values at once, so the assistant can ask for
    // them together. The endpoint is never called.
    if (missing.isNotEmpty) {
      throw ToolError(
        ToolErrorCode.missingParameters,
        detail: 'missing required argument${missing.length > 1 ? 's' : ''} '
            '${missing.map((k) => '"$k"').join(', ')}',
        missing: missing,
        known: {
          for (final e in out.entries)
            if (!_isDefault(props[e.key], e.value) || input[e.key] != null)
              e.key: e.value,
        },
      );
    }
    return out;
  }

  static bool _isDefault(Object? spec, Object? value) =>
      spec is Map && spec.containsKey('default') && spec['default'] == value;

  static Object? _check(String key, Map<String, Object?> spec, Object value) {
    ToolError bad(String why) => ToolError(
      ToolErrorCode.invalidArguments,
      detail: '"$key" $why',
      parameter: key,
    );

    switch (spec['type']) {
      case 'array':
        if (value is! List) throw bad('must be a list');
        final maxItems = spec['maxItems'] as int?;
        if (maxItems != null && value.length > maxItems) {
          throw bad('has too many items');
        }
        final items = (spec['items'] as Map?)?.cast<String, Object?>();
        return [
          for (final v in value)
            if (v != null) items == null ? v : _check(key, items, v),
        ];
      case 'string':
        if (value is! String) throw bad('must be a string');
        final s = value.trim();
        final enumValues = (spec['enum'] as List?)?.cast<String>();
        if (enumValues != null && !enumValues.contains(s)) {
          throw bad('must be one of ${enumValues.join(', ')}');
        }
        final maxLen = spec['maxLength'] as int?;
        if (maxLen != null && s.length > maxLen) throw bad('is too long');
        final minLen = spec['minLength'] as int?;
        if (minLen != null && s.length < minLen) throw bad('is too short');
        final pattern = spec['pattern'] as String?;
        if (pattern != null && !RegExp(pattern).hasMatch(s)) {
          throw bad('has an invalid format');
        }
        return s;
      case 'integer':
        final n = value is int
            ? value
            : (value is num && value == value.roundToDouble())
            ? value.toInt()
            : value is String
            ? int.tryParse(value.trim())
            : null;
        if (n == null) throw bad('must be an integer');
        _range(spec, n, bad);
        return n;
      case 'number':
        final n = value is num
            ? value.toDouble()
            : value is String
            ? double.tryParse(value.trim())
            : null;
        if (n == null) throw bad('must be a number');
        _range(spec, n, bad);
        return n;
      case 'boolean':
        if (value is bool) return value;
        if (value == 'true') return true;
        if (value == 'false') return false;
        throw bad('must be true or false');
      default:
        throw bad('has an unsupported schema type');
    }
  }

  static void _range(
    Map<String, Object?> spec,
    num n,
    ToolError Function(String) bad,
  ) {
    final min = spec['minimum'] as num?;
    final max = spec['maximum'] as num?;
    if (min != null && n < min) throw bad('must be ≥ $min');
    if (max != null && n > max) throw bad('must be ≤ $max');
  }
}
