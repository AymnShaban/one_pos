library;

import 'period_phrases.dart';
import 'period_resolution.dart';

export 'period_resolution.dart';

class PeriodResolver {
  PeriodResolver(DateTime now, {this.weekStart = DateTime.saturday})
    : today = DateTime(now.year, now.month, now.day);

  final DateTime today;

  final int weekStart;

  static String normalize(String input) => PeriodPhrases.normalize(input);

  PeriodResolution resolve(String phrase) {
    final s = normalize(phrase);
    if (s.isEmpty) return const PeriodResolution.failed(PeriodFailure.unknown);

    if (PeriodPhrases.today.contains(s)) return _ok(today, today);
    if (PeriodPhrases.yesterday.contains(s)) {
      final d = today.subtract(const Duration(days: 1));
      return _ok(d, d);
    }
    if (PeriodPhrases.dayBefore.contains(s)) {
      final d = today.subtract(const Duration(days: 2));
      return _ok(d, d);
    }
    if (PeriodPhrases.thisWeek.contains(s)) {
      return _ok(_weekStartOf(today), today);
    }
    if (PeriodPhrases.lastWeek.contains(s)) {
      final start = _weekStartOf(today).subtract(const Duration(days: 7));
      return _ok(start, start.add(const Duration(days: 6)));
    }
    if (PeriodPhrases.thisMonth.contains(s)) {
      return _ok(DateTime(today.year, today.month, 1), today);
    }
    if (PeriodPhrases.lastMonth.contains(s)) {
      return _month(today.year, today.month - 1);
    }
    if (PeriodPhrases.thisYear.contains(s)) {
      return _ok(DateTime(today.year, 1, 1), today);
    }
    if (PeriodPhrases.lastYear.contains(s)) {
      return _ok(
        DateTime(today.year - 1, 1, 1),
        DateTime(today.year - 1, 12, 31),
      );
    }

    final lastN =
        RegExp(
          r'^(?:last|past|اخر)\s+(\d{1,3})\s+(?:days?|ايام|يوم)$',
        ).firstMatch(s) ??
        RegExp(r'^(?:les\s+)?(\d{1,3})\s+derniers\s+jours$').firstMatch(s);
    if (lastN != null) {
      final n = int.parse(lastN.group(1)!);
      if (n < 1 || n > 366) {
        return const PeriodResolution.failed(PeriodFailure.invalid);
      }
      return _ok(today.subtract(Duration(days: n - 1)), today);
    }

    final dates = RegExp(
      r'(\d{4})-(\d{1,2})-(\d{1,2})|(\d{1,2})/(\d{1,2})/(\d{4})',
    ).allMatches(s).toList();
    if (dates.isNotEmpty && dates.length <= 2) {
      final parsed = [for (final m in dates) _parseDate(m)];
      if (parsed.contains(null)) {
        return const PeriodResolution.failed(PeriodFailure.invalid);
      }
      final from = parsed.first!;
      final to = parsed.length == 2 ? parsed.last! : from;
      return _checked(from, to);
    }

    final range = RegExp(
      r'^(?:من|from|du|between|بين)?\s*(?:يوم\s+|the\s+)?(\d{1,2})\s*'
      r'(?:لحد|لغايه|الي|الى|ل|لل|و|to|till|until|and|-|au|a|et)\s*'
      r'(?:يوم\s+|the\s+)?(\d{1,2})(?:\s+(.*))?$',
    ).firstMatch(s);
    if (range != null) {
      final d1 = int.parse(range.group(1)!);
      final d2 = int.parse(range.group(2)!);
      final rest = (range.group(3) ?? '').trim();
      var year = today.year;
      var month = today.month;
      if (rest.isNotEmpty) {
        if (PeriodPhrases.lastMonth.contains(rest)) {
          final m = DateTime(today.year, today.month - 1, 1);
          year = m.year;
          month = m.month;
        } else if (!PeriodPhrases.thisMonth.contains(rest)) {
          return const PeriodResolution.failed(PeriodFailure.unknown);
        }
      }
      final from = _date(year, month, d1);
      final to = _date(year, month, d2);
      if (from == null || to == null) {
        return const PeriodResolution.failed(PeriodFailure.invalid);
      }
      return _checked(from, to);
    }

    return const PeriodResolution.failed(PeriodFailure.unknown);
  }

  DateTime _weekStartOf(DateTime d) {
    final back = (d.weekday - weekStart + 7) % 7;
    return d.subtract(Duration(days: back));
  }

  PeriodResolution _month(int year, int month) {
    final first = DateTime(year, month, 1);
    final last = DateTime(first.year, first.month + 1, 0);
    return _ok(first, last);
  }

  PeriodResolution _checked(DateTime from, DateTime to) {
    if (to.isBefore(from)) {
      return const PeriodResolution.failed(PeriodFailure.invalid);
    }
    if (from.isAfter(today)) {
      return const PeriodResolution.failed(PeriodFailure.future);
    }
    return _ok(from, to.isAfter(today) ? today : to);
  }

  static PeriodResolution _ok(DateTime from, DateTime to) =>
      PeriodResolution.ok(from, to);

  static DateTime? _date(int y, int m, int d) {
    if (m < 1 || m > 12 || d < 1) return null;
    final dt = DateTime(y, m, d);
    return dt.month == m && dt.day == d ? dt : null;
  }

  static DateTime? _parseDate(RegExpMatch m) => m.group(1) != null
      ? _date(
          int.parse(m.group(1)!),
          int.parse(m.group(2)!),
          int.parse(m.group(3)!),
        )
      : _date(
          int.parse(m.group(6)!),
          int.parse(m.group(5)!),
          int.parse(m.group(4)!),
        );
}
