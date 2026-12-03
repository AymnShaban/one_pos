import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:one_pos/core/utils/app_date_format.dart';
import 'package:one_pos/features/main_reports/item_movement_balance/data/models/item_movement_balance_request_model.dart';

const _phoneLocales = ['en_US', 'ar_EG', 'ar', 'ar_SA', 'fa_IR', 'ur_PK'];
final _isoAscii = RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$');

void _simulatePhone(String locale) {
  Intl.systemLocale = locale;
  Intl.defaultLocale = null;
}

void main() {
  setUpAll(initializeDateFormatting);

  final previousSystem = Intl.systemLocale;
  final previousDefault = Intl.defaultLocale;
  tearDown(() {
    Intl.systemLocale = previousSystem;
    Intl.defaultLocale = previousDefault;
  });

  final from = DateTime(2026, 1, 1);
  final to = DateTime(2026, 12, 1, 23, 59);

  for (final locale in _phoneLocales) {
    group('$locale phone', () {
      test('item movement balance sends ISO Latin dates', () {
        _simulatePhone(locale);
        final wire =
            jsonDecode(
                  jsonEncode(
                    ItemMovementBalanceRequestModel.create(
                      fromDate: from,
                      toDate: to,
                    ).toJson(),
                  ),
                )
                as Map<String, dynamic>;
        expect(wire['stDate'], '2026-01-01');
        expect(wire['enDate'], '2026-12-01');
      });

      test('shared API date formatter stays ISO Latin', () {
        _simulatePhone(locale);
        expect(AppDateFormat.ymdDash(from), '2026-01-01');
        expect(AppDateFormat.ymdDash(to), matches(_isoAscii));
      });

      test('pinned API formatter used by invoice profit and vouchers', () {
        _simulatePhone(locale);
        final api = DateFormat('yyyy-MM-dd', 'en_US');
        expect(api.format(from), '2026-01-01');
        expect(api.format(to), matches(_isoAscii));
      });
    });
  }

  test('control: an unpinned formatter breaks on ar_EG and fa_IR', () {
    _simulatePhone('ar_EG');
    expect(DateFormat('yyyy-MM-dd').format(from), isNot(matches(_isoAscii)));
    _simulatePhone('fa_IR');
    expect(DateFormat('yyyy-MM-dd').format(from), isNot(matches(_isoAscii)));
  });

  test('every yyyy-MM-dd DateFormat in lib/ pins an explicit locale', () {
    final call = RegExp(
      r"DateFormat\(\s*'yyyy-MM-dd'\s*(,\s*([^)]*))?\)",
      multiLine: true,
    );
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      for (final m in call.allMatches(file.readAsStringSync())) {
        final locale = m.group(2)?.trim() ?? '';
        if (locale.isEmpty) offenders.add(file.path);
      }
    }
    expect(offenders, isEmpty);
  });
}
