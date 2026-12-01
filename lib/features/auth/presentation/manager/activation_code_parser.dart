const int kActivationCodeGroups = 4;
const int kActivationCodeGroupLength = 4;
const int kActivationCodeLength =
    kActivationCodeGroups * kActivationCodeGroupLength;

String? parseActivationCode(String raw) {
  final cleaned = raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  if (cleaned.length != 16) return null;
  return '${cleaned.substring(0, 4)}-'
      '${cleaned.substring(4, 8)}-'
      '${cleaned.substring(8, 12)}-'
      '${cleaned.substring(12, 16)}';
}

enum PastedCodeStatus {
  empty,

  invalidCharacters,

  tooLong,

  incomplete,

  complete,
}

class PastedActivationCode {
  const PastedActivationCode(this.status, [this.groups = const []]);

  final PastedCodeStatus status;
  final List<String> groups;
}

PastedActivationCode parsePastedActivationCode(String? raw) {
  final compact = (raw ?? '').replaceAll(RegExp(r'[\s\-]'), '');
  if (compact.isEmpty) {
    return const PastedActivationCode(PastedCodeStatus.empty);
  }
  if (!RegExp(r'^[A-Za-z0-9]+$').hasMatch(compact)) {
    return const PastedActivationCode(PastedCodeStatus.invalidCharacters);
  }
  if (compact.length > kActivationCodeLength) {
    return const PastedActivationCode(PastedCodeStatus.tooLong);
  }
  final code = compact.toUpperCase();
  final groups = <String>[
    for (var i = 0; i < code.length; i += kActivationCodeGroupLength)
      code.substring(i, (i + kActivationCodeGroupLength).clamp(0, code.length)),
  ];
  return PastedActivationCode(
    code.length == kActivationCodeLength
        ? PastedCodeStatus.complete
        : PastedCodeStatus.incomplete,
    groups,
  );
}
