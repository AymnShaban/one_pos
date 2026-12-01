import 'package:flutter/widgets.dart';

abstract final class GuardedNavigation {
  static final Map<Object, Route<dynamic>> _open = {};

  static bool isOpen(Object key) => _open[key]?.isActive ?? false;

  static Future<T?> push<T extends Object?>(
    BuildContext context,
    Object key,
    Route<T> route,
  ) async {
    if (isOpen(key)) return null;
    _open[key] = route;
    try {
      return await Navigator.of(context).push(route);
    } finally {
      if (identical(_open[key], route)) _open.remove(key);
    }
  }
}
