import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/main_reports/item_profit_report/data/models/price_types.dart';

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
    final keys = [
      'session_expired',
      'invoice_result_unknown',
      'checkout.select_branch',
      'checkout.customer_required_for_credit',
      'checkout.prices_hidden',
      'stock_taking.fractional_not_supported',
      'pricing_not_allowed',
      'stock_taking.invalid_quantity',
      'printing.bluetooth_off',
      'printing.built_in_unavailable',
      'receipt_designer.logo_failed',
      for (final k in [
        'cancelled',
        'connect_timeout',
        'receive_timeout',
        'send_timeout',
        'connection_failed',
        'unauthorized',
        'forbidden',
        'unavailable',
        'file_too_large',
        'not_found',
        'opened_elsewhere',
        'code_verification',
        'unexpected',
        'server_error',
      ])
        'network_errors.$k',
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

  Set<String> literalKeysUsedInLib() {
    final pattern = RegExp(
      r'''(['"])([A-Za-z][A-Za-z0-9_ ]*(?:\.[A-Za-z0-9_]+)*)\1\.tr\(''',
    );
    final keys = <String>{};
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      for (final m in pattern.allMatches(f.readAsStringSync())) {
        final key = m.group(2)!;
        if (key != 'key') keys.add(key);
      }
    }
    return keys;
  }

  final used = literalKeysUsedInLib();

  test('UI-018: the key scan sees both quote styles', () {
    expect(used, contains('cannot_select_account_and_client'));
    expect(used.length, greaterThan(500));
  });

  for (final entry in {'ar': ar, 'en': en, 'fr': fr}.entries) {
    test('UI-003: every literal key.tr() used in lib/ exists in '
        '${entry.key}.json', () {
      final missing = used.where((k) => !entry.value.containsKey(k)).toList()
        ..sort();
      expect(missing, isEmpty);
    });
  }

  test('UX-010: English and French values contain no Arabic text', () {
    final arabic = RegExp(r'[؀-ۿ]');
    for (final m in [en, fr]) {
      final leaked = m.entries
          .where((e) => arabic.hasMatch(e.value))
          .map((e) => e.key)
          .toList();
      expect(leaked, isEmpty);
    }
  });

  test('UI-005: every price type label key exists in ar, en and fr', () {
    final keys = {for (final p in priceTypes) p.name};
    for (final m in [ar, en, fr]) {
      expect(keys.where((k) => !m.containsKey(k)), isEmpty);
    }
    expect(ar['price_type.half_wholesale'], 'نصف الجملة');
  });
}
