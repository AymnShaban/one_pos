enum PeriodFailure { unknown, future, invalid }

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
