/// Resolves natural period phrases ("النهارده", "امبارح", "الأسبوع ده",
/// "الشهر اللي فات", "من ١ لـ ١٥", "last week", "hier", "2026-11-01 to
/// 2026-11-15") to a date range, against an injected clock.
///
/// Deterministic and offline: the model passes the user's phrase as the
/// `period` argument and the tool resolves it here, so "yesterday" can never
/// be mis-computed by the model. Unknown / future / impossible phrases are
/// reported (never guessed) so the assistant asks again.
library;

/// Outcome of [PeriodResolver.resolve].
enum PeriodFailure {
  /// Not a period phrase this resolver understands.
  unknown,

  /// The period starts after today.
  future,

  /// A day / month that does not exist, or start after end.
  invalid,
}

class PeriodResolution {
  const PeriodResolution.ok(DateTime this.from, DateTime this.to)
    : failure = null;
  const PeriodResolution.failed(PeriodFailure this.failure)
    : from = null,
      to = null;

  final DateTime? from;
  final DateTime? to;
  final PeriodFailure? failure;

  bool get isOk => failure == null;

  @override
  String toString() => isOk ? 'PeriodResolution($from → $to)' : '$failure';
}

class PeriodResolver {
  PeriodResolver(DateTime now, {this.weekStart = DateTime.saturday})
    : today = DateTime(now.year, now.month, now.day);

  final DateTime today;

  /// First day of the week. Saturday by default (the convention in the
  /// app's markets, Egypt and the Gulf).
  final int weekStart;

  // ── phrase tables (already normalized: see [normalize]) ──
  static const _today = {
    'today',
    'اليوم',
    'النهارده',
    'انهارده',
    'النهارده بس',
    "aujourd'hui",
    'aujourdhui',
    'aujourd hui',
  };
  static const _yesterday = {
    'yesterday',
    'امبارح',
    'مبارح',
    'امس',
    'البارحه',
    'يوم امس',
    'hier',
  };
  static const _dayBefore = {
    'the day before yesterday',
    'day before yesterday',
    'اول امبارح',
    'اول امس',
    'avant-hier',
    'avant hier',
  };
  static const _thisWeek = {
    'this week',
    'الاسبوع ده',
    'الاسبوع دا',
    'الاسبوع دي',
    'هذا الاسبوع',
    'الاسبوع الحالي',
    'الاسبوع',
    'cette semaine',
  };
  static const _lastWeek = {
    'last week',
    'previous week',
    'الاسبوع اللي فات',
    'الاسبوع الي فات',
    'الاسبوع الماضي',
    'الاسبوع السابق',
    'la semaine derniere',
    'semaine derniere',
  };
  static const _thisMonth = {
    'this month',
    'الشهر ده',
    'الشهر دا',
    'هذا الشهر',
    'الشهر الحالي',
    'الشهر',
    'ce mois',
    'ce mois-ci',
    'ce mois ci',
  };
  static const _lastMonth = {
    'last month',
    'previous month',
    'الشهر اللي فات',
    'الشهر الي فات',
    'الشهر الماضي',
    'الشهر السابق',
    'le mois dernier',
    'mois dernier',
  };
  static const _thisYear = {
    'this year',
    'السنه دي',
    'السنه ده',
    'هذه السنه',
    'هذا العام',
    'العام الحالي',
    'السنه الحاليه',
    'السنه',
    'cette annee',
  };
  static const _lastYear = {
    'last year',
    'previous year',
    'السنه اللي فاتت',
    'السنه اللي فات',
    'السنه الماضيه',
    'العام الماضي',
    'العام اللي فات',
    "l'annee derniere",
    'annee derniere',
  };

  /// Lower-cases, maps Arabic-Indic / Persian digits to ASCII, removes
  /// tashkeel / tatweel, unifies alef / ta marbuta / alef maqsura, strips
  /// French accents and punctuation, collapses spaces, and drops filler
  /// words ("sales", "مبيعات", "of"...) is NOT done: only exact phrases and
  /// the patterns below are accepted.
  static String normalize(String input) {
    final b = StringBuffer();
    for (final r in input.toLowerCase().runes) {
      if (r >= 0x0660 && r <= 0x0669) {
        b.writeCharCode(0x30 + r - 0x0660); // ٠-٩
      } else if (r >= 0x06F0 && r <= 0x06F9) {
        b.writeCharCode(0x30 + r - 0x06F0); // ۰-۹
      } else if ((r >= 0x064B && r <= 0x0652) || r == 0x0640) {
        // tashkeel, tatweel: drop
      } else if (r == 0x0623 || r == 0x0625 || r == 0x0622) {
        b.write('ا'); // أ إ آ
      } else if (r == 0x0629) {
        b.write('ه'); // ة
      } else if (r == 0x0649) {
        b.write('ي'); // ى
      } else {
        b.writeCharCode(r);
      }
    }
    var s = b.toString();
    const accents = {
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'à': 'a',
      'â': 'a',
      'ù': 'u',
      'û': 'u',
      'ô': 'o',
      'î': 'i',
      'ï': 'i',
      'ç': 'c',
      '’': "'",
    };
    accents.forEach((k, v) => s = s.replaceAll(k, v));
    s = s.replaceAll(RegExp(r'[?؟!.,،؛;:"«»()]'), ' ');
    // "و" (and) glued to the first word: "وامبارح" → "امبارح".
    s = s.replaceAll(RegExp(r'^\s*و(?=\S)'), '');
    s = s.replaceAll(RegExp(r'^\s*(and|et)\s+'), '');
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  PeriodResolution resolve(String phrase) {
    final s = normalize(phrase);
    if (s.isEmpty) return const PeriodResolution.failed(PeriodFailure.unknown);

    if (_today.contains(s)) return _ok(today, today);
    if (_yesterday.contains(s)) {
      final d = today.subtract(const Duration(days: 1));
      return _ok(d, d);
    }
    if (_dayBefore.contains(s)) {
      final d = today.subtract(const Duration(days: 2));
      return _ok(d, d);
    }
    if (_thisWeek.contains(s)) return _ok(_weekStartOf(today), today);
    if (_lastWeek.contains(s)) {
      final start = _weekStartOf(today).subtract(const Duration(days: 7));
      return _ok(start, start.add(const Duration(days: 6)));
    }
    if (_thisMonth.contains(s)) {
      return _ok(DateTime(today.year, today.month, 1), today);
    }
    if (_lastMonth.contains(s)) return _month(today.year, today.month - 1);
    if (_thisYear.contains(s)) return _ok(DateTime(today.year, 1, 1), today);
    if (_lastYear.contains(s)) {
      return _ok(
        DateTime(today.year - 1, 1, 1),
        DateTime(today.year - 1, 12, 31),
      );
    }

    // "last 7 days" / "آخر 7 أيام" / "les 7 derniers jours"
    final lastN =
        RegExp(r'^(?:last|past|اخر)\s+(\d{1,3})\s+(?:days?|ايام|يوم)$')
            .firstMatch(s) ??
        RegExp(r'^(?:les\s+)?(\d{1,3})\s+derniers\s+jours$').firstMatch(s);
    if (lastN != null) {
      final n = int.parse(lastN.group(1)!);
      if (n < 1 || n > 366) {
        return const PeriodResolution.failed(PeriodFailure.invalid);
      }
      return _ok(today.subtract(Duration(days: n - 1)), today);
    }

    // Explicit dates: "2026-11-01 to 2026-11-15", "من 01/11/2026 الى 15/11/2026",
    // or a single date.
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

    // Day-of-month range: "من 1 لـ 15", "من 1 الى 15 الشهر اللي فات",
    // "from 1 to 15", "du 1 au 15", optionally followed by a month phrase.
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
        if (_lastMonth.contains(rest)) {
          final m = DateTime(today.year, today.month - 1, 1);
          year = m.year;
          month = m.month;
        } else if (!_thisMonth.contains(rest)) {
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

  /// A future end is clamped to today (no data exists after today); a
  /// future start is rejected so the assistant asks again.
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
