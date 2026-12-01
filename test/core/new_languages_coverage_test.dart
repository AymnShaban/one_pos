import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

List<MapEntry<String, String>> _flat(Map<String, dynamic> m, [String p = '']) {
  final out = <MapEntry<String, String>>[];
  m.forEach((k, v) {
    final key = p.isEmpty ? k : '$p.$k';
    if (v is Map<String, dynamic>) {
      out.addAll(_flat(v, key));
    } else {
      out.add(MapEntry(key, '$v'));
    }
  });
  return out;
}

List<MapEntry<String, String>> _load(String lang) => _flat(
  jsonDecode(File('assets/translation/$lang.json').readAsStringSync())
      as Map<String, dynamic>,
);

Set<String> _placeholders(String v) =>
    RegExp(r'\{[^}]*\}').allMatches(v).map((m) => m.group(0)!).toSet();

Set<String> _usedKeys() {
  final pattern = RegExp(
    r'''(['"])([A-Za-z][A-Za-z0-9_ ]*(?:\.[A-Za-z0-9_]+)*)\1\.tr\(''',
  );
  final keys = <String>{};
  for (final f in Directory('lib').listSync(recursive: true)) {
    if (f is! File || !f.path.endsWith('.dart')) continue;
    for (final m in pattern.allMatches(f.readAsStringSync())) {
      if (m.group(2) != 'key') keys.add(m.group(2)!);
    }
  }
  return keys;
}

void main() {
  final en = _load('en');
  final enMap = Map.fromEntries(en);
  final used = _usedKeys();
  final scripts = {
    'fa': RegExp(r'[؀-ۿ]'),
    'ur': RegExp(r'[؀-ۿ]'),
    'hi': RegExp(r'[ऀ-ॿ]'),
  };

  for (final lang in ['fa', 'ur', 'hi']) {
    group('$lang.json', () {
      final entries = _load(lang);
      final map = Map.fromEntries(entries);

      test('has exactly the English key set in the same order', () {
        expect(
          entries.map((e) => e.key).toList(),
          en.map((e) => e.key).toList(),
        );
      });

      test('has no empty values', () {
        expect(
          entries.where((e) => e.value.trim().isEmpty).map((e) => e.key),
          isEmpty,
        );
      });

      test('keeps every placeholder of the English text', () {
        final broken = entries
            .where(
              (e) => !_setEquals(
                _placeholders(e.value),
                _placeholders(enMap[e.key]!),
              ),
            )
            .map((e) => e.key)
            .toList();
        expect(broken, isEmpty);
      });

      test('every literal key used in lib exists', () {
        expect(
          used.where((k) => !map.containsKey(k)).toList()..sort(),
          isEmpty,
        );
      });

      test('values are written in the language script', () {
        final latinOnly = entries
            .where((e) => RegExp('[A-Za-z]').hasMatch(e.value))
            .where((e) => !scripts[lang]!.hasMatch(e.value))
            .where((e) => e.value != enMap[e.key])
            .map((e) => e.key)
            .toList();
        expect(latinOnly, isEmpty);
        final untranslated = entries
            .where((e) => e.value == enMap[e.key])
            .where((e) => RegExp('[a-z]{4,}').hasMatch(e.value))
            .map((e) => e.key)
            .toList();
        expect(
          untranslated.length,
          lessThan(25),
          reason: untranslated.join(', '),
        );
      });
    });
  }
}

bool _setEquals(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);
