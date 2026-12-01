class AnswerGrounding {
  const AnswerGrounding._();

  static const Map<String, String> _digits = {
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
    '۰': '0',
    '۱': '1',
    '۲': '2',
    '۳': '3',
    '۴': '4',
    '۵': '5',
    '۶': '6',
    '۷': '7',
    '۸': '8',
    '۹': '9',
  };

  static final RegExp _number = RegExp(r'\d+(?:\.\d+)?');
  static final RegExp _grouping = RegExp(r'(?<=\d)[,٬](?=\d{3}\b)');

  static String normalize(String text) {
    final ascii = text.split('').map((c) => _digits[c] ?? c).join();
    return ascii.replaceAll('٫', '.').replaceAll(_grouping, '');
  }

  static List<String> numbersIn(String text) => [
    for (final m in _number.allMatches(normalize(text))) m.group(0)!,
  ];

  static bool _significant(String n) => n.contains('.') || n.length > 1;

  static int _decimals(String n) {
    final dot = n.indexOf('.');
    return dot < 0 ? 0 : n.length - dot - 1;
  }

  static bool _matches(String claimed, Iterable<String> known) {
    final value = double.tryParse(claimed);
    if (value == null) return false;
    final places = _decimals(claimed);
    for (final k in known) {
      final e = double.tryParse(k);
      if (e == null) continue;
      if (e == value) return true;
      if (_decimals(k) > places &&
          double.parse(e.toStringAsFixed(places)) == value) {
        return true;
      }
    }
    return false;
  }

  static List<String> unverified({
    required String answer,
    required Iterable<String> evidence,
    required String prompt,
    required DateTime today,
  }) {
    final known = <String>{
      for (final e in evidence) ...numbersIn(e),
      ...numbersIn(prompt),
      '${today.year}',
      '${today.month}'.padLeft(2, '0'),
      '${today.day}'.padLeft(2, '0'),
    };
    return [
      for (final n in numbersIn(answer))
        if (_significant(n) && !_matches(n, known)) n,
    ];
  }

  static bool promisesData(String answer) {
    final t = answer.trimRight();
    return t.endsWith(':') || t.endsWith('：');
  }
}
