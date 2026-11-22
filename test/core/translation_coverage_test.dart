// UI-001 / UI-002: translation file coverage. Reads the real asset files.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, String> _flat(Map<String, dynamic> m, [String prefix = '']) {
  final out = <String, String>{};
  m.forEach((k, v) {
    final key = prefix.isEmpty ? k : '$prefix.$k';
    if (v is Map<String, dynamic>) {
      out.addAll(_flat(v, key));
    } else {
      out[key] = '$v';
    }
  });
  return out;
}

Map<String, String> _load(String lang) => _flat(
  jsonDecode(File('assets/translation/$lang.json').readAsStringSync())
      as Map<String, dynamic>,
);

void main() {
  final ar = _load('ar');
  final en = _load('en');
  final fr = _load('fr');

  test('every Arabic key exists in English (UI-002)', () {
    final missing = ar.keys.where((k) => !en.containsKey(k)).toList();
    expect(missing, isEmpty);
  });

  test('main.dart enables fallback translations (UI-001)', () {
    final main = File('lib/main.dart').readAsStringSync();
    expect(main, contains('useFallbackTranslations: true'));
  });

  test('keys added by the remediation exist in ar, en and fr', () {
    const keys = [
      'session_expired',
      'invoice_result_unknown',
      'checkout.select_branch',
      'checkout.customer_required_for_credit',
      'checkout.prices_hidden',
      'stock_taking.fractional_not_supported',
    ];
    for (final k in keys) {
      expect(ar[k], isNotNull, reason: 'ar: $k');
      expect(en[k], isNotNull, reason: 'en: $k');
      expect(fr[k], isNotNull, reason: 'fr: $k');
    }
    expect(
      ar['session_expired'],
      'انتهت صلاحية الجلسة، من فضلك سجل الدخول مرة أخرى.',
    );
    expect(
      en['session_expired'],
      'Your session has expired. Please log in again.',
    );
  });

  test('UI-003: every literal key.tr() used in lib/ exists in ar.json', () {
    final pattern = RegExp(r"'([a-z][a-z0-9_]*(?:\.[a-z0-9_]+)*)'\.tr\(");
    final missing = <String>{};
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      for (final m in pattern.allMatches(f.readAsStringSync())) {
        final key = m.group(1)!;
        if (key == 'key') continue; // generic helper parameter, not a key
        if (!ar.containsKey(key)) missing.add(key);
      }
    }
    expect(missing, isEmpty);
  });
}
