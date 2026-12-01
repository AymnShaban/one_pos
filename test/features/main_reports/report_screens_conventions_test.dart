import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const roots = [
    'lib/features/main_reports',
    'lib/features/customer_account_statement',
  ];

  final screens = [
    for (final root in roots)
      ...Directory(root)
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => RegExp(r'[\\/]screens?[\\/]').hasMatch(f.path)),
  ]..sort((a, b) => a.path.compareTo(b.path));

  test('discovers the report screens', () {
    expect(screens.length, greaterThanOrEqualTo(21));
  });

  for (final file in screens) {
    final name = file.uri.pathSegments.last;
    final source = file.readAsStringSync();

    group(name, () {
      test('is at most 250 lines', () {
        final lines = source.trimRight().split('\n').length;
        expect(lines, lessThanOrEqualTo(250), reason: file.path);
      });

      test('contains no comments', () {
        final withoutStrings = source.replaceAll(
          RegExp(
            r"'(?:\\.|[^'\\\n])*'|"
            r'"(?:\\.|[^"\\\n])*"',
          ),
          "''",
        );
        expect(withoutStrings.contains('//'), isFalse, reason: file.path);
        expect(withoutStrings.contains('/*'), isFalse, reason: file.path);
      });

      test('uses the standardized ReportAppBar', () {
        final appBars = RegExp(r'appBar:\s*(\w+)\(').allMatches(source);
        expect(appBars, isNotEmpty, reason: file.path);
        for (final appBar in appBars) {
          expect(appBar.group(1), 'ReportAppBar', reason: file.path);
        }
        expect(
          RegExp(r'\b(Gradient)?AppBar\(').hasMatch(source),
          isFalse,
          reason: 'builds its own AppBar in ${file.path}',
        );
      });
    });
  }
}
