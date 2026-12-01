import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:one_pos/features/customer_account_statement/data/models/report_source_request_model.dart';

final _isoDate = RegExp(r'^\d{4}-\d{2}-\d{2}$');
final _asciiDigits = RegExp(r'^[0-9-]+$');

void main() {
  setUpAll(initializeDateFormatting);

  final previousSystem = Intl.systemLocale;
  final previousDefault = Intl.defaultLocale;
  tearDown(() {
    Intl.systemLocale = previousSystem;
    Intl.defaultLocale = previousDefault;
  });

  for (final phoneLocale in ['en_US', 'ar', 'ar_EG', 'ar_SA', 'fa_IR', 'ur_PK']) {
    test('statement dates stay ISO with Latin digits on a $phoneLocale phone', () {
      Intl.systemLocale = phoneLocale;
      Intl.defaultLocale = null;
      final body = CustomerStatementRequestModel.create(
        fromAccountId: '52',
        toAccountId: '60',
        fromDate: DateTime(2026, 1, 1),
        toDate: DateTime(2026, 12, 1),
        reportSources: [ReportSourceModel(value: 1, text: 's', checked: true)],
      ).toJson();
      final wire = jsonDecode(jsonEncode(body)) as Map<String, dynamic>;
      final request = wire['Request'] as Map<String, dynamic>;

      expect(request['FromDate'], '2026-01-01');
      expect(request['ToDate'], '2026-12-01');
      expect(request['FromDate'], matches(_isoDate));
      expect(request['ToDate'], matches(_asciiDigits));
      expect(wire['SelectedReportSources'], isA<List<dynamic>>());
    });
  }
}
