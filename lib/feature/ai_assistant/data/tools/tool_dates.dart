import '../../domain/assistant_tool.dart';
import '../../domain/period_resolver.dart';
import 'tool_support.dart';

/// Date-range parameters shared by every period report.
abstract final class ToolDates {
  static const Map<String, Object?> period = {
    'type': 'string',
    'description':
        'The period exactly as the user said it, in any language: "today", '
        '"امبارح", "النهارده", "الأسبوع ده", "الشهر اللي فات", "من ١ لـ ١٥", '
        '"last week", "hier". Resolved by the app against today. Prefer this '
        'over from_date/to_date for relative periods.',
    'maxLength': 60,
  };

  static const Map<String, Object?> fromDate = {
    'type': 'string',
    'description': 'Explicit start date yyyy-MM-dd (only for exact dates).',
    'pattern': ToolSupport.datePattern,
  };

  static const Map<String, Object?> toDate = {
    'type': 'string',
    'description': 'Explicit end date yyyy-MM-dd, inclusive (default: today).',
    'pattern': ToolSupport.datePattern,
  };

  /// The three properties, for a tool schema.
  static const Map<String, Object?> properties = {
    'period': period,
    'from_date': fromDate,
    'to_date': toDate,
  };
}

enum DefaultFrom { today, monthStart, yearStart }

class ToolDateRange {
  const ToolDateRange(this.from, this.to);
  final DateTime from;
  final DateTime to;

  /// End of the last day (for APIs taking a timestamp).
  DateTime get toEndOfDay => DateTime(to.year, to.month, to.day, 23, 59, 59);
  String get label =>
      '${ToolSupport.displayDate(from)} – ${ToolSupport.displayDate(to)}';
}

/// Resolves `period` / `from_date` / `to_date` (explicit dates win) or the
/// tool's default. An unknown phrase, a start in the future or an invalid
/// range is an `invalid_arguments` error ON A PARAMETER, so the assistant
/// asks the user again instead of guessing.
ToolDateRange resolveToolRange(
  Map<String, Object?> args,
  ToolCallContext ctx,
  DefaultFrom def, {
  int maxDays = 366,
}) {
  final today = DateTime(ctx.now.year, ctx.now.month, ctx.now.day);
  final phrase = args['period'] as String?;
  final hasDates = args['from_date'] != null || args['to_date'] != null;

  DateTime from;
  DateTime to;
  if (phrase != null && !hasDates) {
    final r = PeriodResolver(ctx.now).resolve(phrase);
    if (!r.isOk) {
      throw ToolError(
        ToolErrorCode.invalidArguments,
        parameter: 'period',
        detail: switch (r.failure!) {
          PeriodFailure.future => 'the period "$phrase" is in the future',
          PeriodFailure.invalid => 'the period "$phrase" is not a valid date',
          PeriodFailure.unknown => 'the period "$phrase" was not understood',
        },
      );
    }
    from = r.from!;
    to = r.to!;
  } else {
    from = args['from_date'] == null
        ? switch (def) {
            DefaultFrom.today => today,
            DefaultFrom.monthStart => DateTime(today.year, today.month, 1),
            DefaultFrom.yearStart => DateTime(today.year, 1, 1),
          }
        : _parse(args['from_date'] as String, 'from_date');
    to = args['to_date'] == null
        ? today
        : _parse(args['to_date'] as String, 'to_date');
  }
  if (from.isAfter(today)) {
    throw ToolError(
      ToolErrorCode.invalidArguments,
      parameter: phrase != null && !hasDates ? 'period' : 'from_date',
      detail: 'the start date is in the future',
    );
  }
  if (to.isBefore(from)) {
    throw ToolError(
      ToolErrorCode.invalidArguments,
      parameter: phrase != null && !hasDates ? 'period' : 'to_date',
      detail: 'to_date is before from_date',
    );
  }
  if (to.difference(from).inDays > maxDays) {
    throw ToolError(
      ToolErrorCode.invalidArguments,
      parameter: phrase != null && !hasDates ? 'period' : 'from_date',
      detail: 'range longer than $maxDays days',
    );
  }
  return ToolDateRange(from, to);
}

DateTime _parse(String s, String key) {
  try {
    return ToolSupport.parseYmd(s);
  } on ToolError {
    throw ToolError(
      ToolErrorCode.invalidArguments,
      parameter: key,
      detail: 'bad date "$s"',
    );
  }
}

/// Picks ONE record for a user-given name, never silently: an exact name /
/// code match wins; otherwise one partial match is used; several partial
/// matches → `ambiguous_match` with candidates; none → `not_found`.
T pickOne<T>(
  List<T> all,
  String query, {
  required String parameter,
  required List<String?> Function(T) names,
  String? Function(T)? code,
  required String Function(T) label,
  String? Function(T)? detail,
  bool prefiltered = false,
}) {
  final q = query.trim().toLowerCase();
  bool exact(T x) =>
      names(x).any((n) => (n ?? '').trim().toLowerCase() == q) ||
      (code != null && (code(x) ?? '').trim().toLowerCase() == q);
  final exactHits = all.where(exact).toList();
  if (exactHits.length == 1) return exactHits.single;
  final hits = exactHits.isNotEmpty
      ? exactHits
      : prefiltered // the endpoint already searched (name / code / barcode)
      ? all
      : all
            .where(
              (x) =>
                  names(x).any((n) => (n ?? '').toLowerCase().contains(q)) ||
                  (code != null && (code(x) ?? '').toLowerCase() == q),
            )
            .toList();
  if (hits.isEmpty) {
    throw ToolError(
      ToolErrorCode.notFound,
      parameter: parameter,
      detail: 'no match for "$query"',
    );
  }
  if (hits.length == 1) return hits.single;
  throw ToolError(
    ToolErrorCode.ambiguousMatch,
    parameter: parameter,
    detail: query,
    candidates: [
      for (final h in hits.take(6))
        ToolCandidate(label(h), detail: detail?.call(h)),
    ],
  );
}
