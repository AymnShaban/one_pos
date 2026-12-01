import 'dart:convert';

class PendingRequest {
  const PendingRequest({
    required this.toolName,
    this.known = const {},
    this.needed = const [],
    this.reason = 'missing',
    this.failures = 0,
  });

  final String toolName;
  final Map<String, Object?> known;
  final List<String> needed;

  final String reason;

  final int failures;

  String describe({required int maxClarifications}) {
    final known = this.known.isEmpty ? 'none' : jsonEncode(this.known);
    final needed = this.needed.isEmpty ? 'the answer' : this.needed.join(', ');
    final exhausted = failures > maxClarifications;
    return 'PENDING REQUEST: you are waiting for $needed to call $toolName. '
        'Arguments already known: $known. '
        '${failures > 0 ? 'Invalid answers so far: $failures. ' : ''}'
        'If the user\'s latest message answers it, call $toolName NOW with the '
        'known arguments plus the answer; do not ask again for known values. '
        '${exhausted ? 'The user already failed $failures times: do not ask again; offer to cancel. ' : ''}'
        'If the user cancels ("cancel", "إلغاء", "خلاص", "annuler") or asks '
        'about something else, drop this request and follow the new one.';
  }

  @override
  String toString() =>
      'PendingRequest($toolName, known: $known, needed: $needed, $reason, failures: $failures)';
}

class LastToolCall {
  const LastToolCall(this.toolName, this.args);
  final String toolName;
  final Map<String, Object?> args;

  String describe() =>
      'LAST LOOKUP: $toolName with ${args.isEmpty ? '{}' : jsonEncode(args)}. '
      'For a short follow-up ("and yesterday?", "وامبارح؟", "same for branch '
      'X") call $toolName again with the same arguments, changing only what '
      'the user changed. Do not ask again for values you already have.';
}
