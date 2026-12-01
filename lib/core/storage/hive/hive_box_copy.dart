import 'package:hive_flutter/hive_flutter.dart';

class OpenedBox<T> {
  const OpenedBox(this.box, {this.inMemoryFallback = false});

  final Box<T> box;

  final bool inMemoryFallback;
}

String? verifyHiveBoxCopy(Map<dynamic, dynamic> original, Map copy) {
  if (original.length != copy.length) {
    return 'entry count ${copy.length} != ${original.length}';
  }
  for (final key in original.keys) {
    if (!copy.containsKey(key)) return 'missing key';
    if (!_equivalent(original[key], copy[key])) return 'value mismatch';
  }
  return null;
}

bool _equivalent(Object? a, Object? b) {
  if (a == b) return true;
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    return a.keys.every((k) => b.containsKey(k) && _equivalent(a[k], b[k]));
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_equivalent(a[i], b[i])) return false;
    }
    return true;
  }
  if (a == null || b == null) return false;
  if (a is num || a is String || a is bool || a is DateTime) return false;
  return a.runtimeType == b.runtimeType;
}
