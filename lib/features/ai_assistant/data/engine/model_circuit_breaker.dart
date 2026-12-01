class ModelCircuitBreaker {
  ModelCircuitBreaker({
    required this.threshold,
    required this.cooldown,
    required DateTime Function() clock,
  }) : _clock = clock;

  final int threshold;
  final Duration cooldown;
  final DateTime Function() _clock;

  final Map<String, int> _failures = {};
  final Map<String, DateTime> _openUntil = {};

  bool isOpen(String model) {
    final until = _openUntil[model];
    return until != null && _clock().isBefore(until);
  }

  void recordSuccess(String model) {
    _failures.remove(model);
    _openUntil.remove(model);
  }

  bool recordFailure(String model) {
    final n = (_failures[model] ?? 0) + 1;
    _failures[model] = n;
    if (n < threshold) return false;
    _openUntil[model] = _clock().add(cooldown);
    return true;
  }
}
