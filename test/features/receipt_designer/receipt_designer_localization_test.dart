import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';

Map<String, dynamic> loadJson(String lang) =>
    json.decode(File('assets/translation/$lang.json').readAsStringSync())
        as Map<String, dynamic>;

const topLevelKeys = <String>[
  'title',
  'company_info',
  'company_hint',
  'save_draft',
  'draft_saved',
  'activate',
  'activate_title',
  'activate_msg',
  'activated',
  'reset',
  'reset_title',
  'reset_msg',
  'discard_title',
  'discard_msg',
  'elements',
  'add_element',
  'remove',
  'branding_locked',
  'sample_preview',
  'alignment',
  'font_size',
  'bold',
  'custom_text',
  'logo_height',
  'spacing',
  'upload_logo',
  'simplified_tax_invoice',
  'sales_invoice',
  'sales_return',
  'sales',
  'tab_preview',
  'unsaved',
  'visible',
  'align_start',
  'align_center',
  'align_end',
];

const colKeys = <String>['item', 'qty', 'price', 'total'];

void main() {
  final langs = ['en', 'ar', 'fr'];

  group('receipt_designer localization completeness', () {
    for (final lang in langs) {
      test('$lang has every receipt_designer.* key, non-empty', () {
        final rd = loadJson(lang)['receipt_designer'];
        expect(rd, isA<Map>(), reason: '$lang missing receipt_designer');
        final map = (rd as Map).cast<String, dynamic>();

        for (final k in topLevelKeys) {
          expect(
            map[k],
            isA<String>(),
            reason: 'Missing receipt_designer.$k in $lang',
          );
          expect(
            (map[k] as String).trim(),
            isNotEmpty,
            reason: 'Empty receipt_designer.$k in $lang',
          );
        }

        final element = (map['element'] as Map).cast<String, dynamic>();
        for (final t in ReceiptElementType.values) {
          expect(
            element[t.name],
            isA<String>(),
            reason: 'Missing receipt_designer.element.${t.name} in $lang',
          );
          expect(
            (element[t.name] as String).trim(),
            isNotEmpty,
            reason: 'Empty receipt_designer.element.${t.name} in $lang',
          );
        }

        final col = (map['col'] as Map).cast<String, dynamic>();
        for (final k in colKeys) {
          expect(
            (col[k] as String).trim(),
            isNotEmpty,
            reason: 'Missing/empty receipt_designer.col.$k in $lang',
          );
        }
      });

      test('$lang has the Settings entry keys', () {
        final s = (loadJson(lang)['settings'] as Map).cast<String, dynamic>();
        for (final k in [
          'printing',
          'receipt_designer',
          'receipt_designer_subtitle',
        ]) {
          expect(
            (s[k] as String?)?.trim() ?? '',
            isNotEmpty,
            reason: 'Missing/empty settings.$k in $lang',
          );
        }
      });
    }

    test('Arabic labels are genuinely translated (not English copies)', () {
      final en = (loadJson('en')['receipt_designer'] as Map)['element'] as Map;
      final ar = (loadJson('ar')['receipt_designer'] as Map)['element'] as Map;
      for (final k in ['companyName', 'invoiceNumber', 'total', 'customer']) {
        expect(ar[k], isNot(en[k]), reason: 'ar.$k looks like an English copy');
      }
    });
  });
}
