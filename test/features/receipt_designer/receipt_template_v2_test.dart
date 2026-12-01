import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';

void main() {
  group('ReceiptTemplate v2 schema', () {
    test('currentSchemaVersion is 2', () {
      expect(ReceiptTemplate.currentSchemaVersion, 2);
    });

    test('defaultTemplate is all single-column rows, order preserved', () {
      final t = ReceiptTemplate.defaultTemplate();
      expect(t.rows, isNotEmpty);
      final multi = t.rows.where((r) => r.columns.length > 1).toList();
      expect(multi.map((r) => r.id), ['row_info_end']);
      expect(
        multi.single.columns.first.elements.single.type,
        ReceiptElementType.divider,
      );
      expect(multi.single.columns.last.elements, isEmpty);
      expect(
        t.elements.firstWhere((e) => e.type != ReceiptElementType.spacer).type,
        ReceiptElementType.companyLogo,
      );
      expect(t.elements.length, t.rows.length);
    });

    test('v2 encode → decode round-trips rows, columns and flex', () {
      const el1 = ReceiptElement(
        id: 'n',
        type: ReceiptElementType.invoiceNumber,
      );
      const el2 = ReceiptElement(
        id: 'd',
        type: ReceiptElementType.invoiceDateTime,
      );
      final original = ReceiptTemplate(
        name: 'Custom',
        rows: [
          ReceiptRow(
            id: 'r1',
            columns: [
              ReceiptColumn(flex: 7, elements: const [el1]),
              ReceiptColumn(flex: 3, elements: const [el2]),
            ],
          ),
        ],
      );

      final decoded = ReceiptTemplate.decode(original.encode());
      expect(decoded.schemaVersion, 2);
      expect(decoded.rows.length, 1);
      expect(decoded.rows.first.columns.length, 2);
      expect(decoded.rows.first.columns[0].flex, 7);
      expect(decoded.rows.first.columns[1].flex, 3);
      expect(decoded.rows.first.columns[0].elements.first.id, 'n');
      expect(decoded.rows.first.columns[1].elements.first.id, 'd');
    });
  });

  group('v1 → v2 migration (no data loss)', () {
    const v1 = '''
    {
      "schemaVersion": 1,
      "name": "Legacy",
      "paperWidth": "mm58",
      "elements": [
        {"id":"a","type":"companyName","visible":true,"align":"center","fontSize":18,"bold":true},
        {"id":"b","type":"total","visible":false,"align":"right","fontSize":14,"bold":true}
      ]
    }''';

    test('each v1 element becomes its own full-width row, order preserved', () {
      final t = ReceiptTemplate.decode(v1);
      expect(t.schemaVersion, 2);
      expect(t.name, 'Legacy');
      expect(t.paperWidth, ReceiptPaperWidth.mm58);
      expect(t.rows.length, 2);
      expect(t.rows.every((r) => r.columns.length == 1), isTrue);
      expect(t.elements.map((e) => e.id), ['a', 'b']);
    });

    test('per-element settings survive migration', () {
      final t = ReceiptTemplate.decode(v1);
      final a = t.elements[0];
      final b = t.elements[1];
      expect(a.type, ReceiptElementType.companyName);
      expect(a.fontSize, 18);
      expect(a.bold, isTrue);
      expect(b.visible, isFalse);
      expect(b.align, ReceiptAlign.right);
    });
  });

  group('safe decode fallbacks', () {
    test('garbage → default template', () {
      final t = ReceiptTemplate.decode('{not json');
      expect(t.name, 'Default');
      expect(t.rows, isNotEmpty);
    });

    test('empty v2 rows → default template', () {
      final t = ReceiptTemplate.decode('{"schemaVersion":2,"rows":[]}');
      expect(t.name, 'Default');
      expect(t.rows, isNotEmpty);
    });

    test('null/empty raw → default template', () {
      expect(ReceiptTemplate.decode(null).rows, isNotEmpty);
      expect(ReceiptTemplate.decode('   ').rows, isNotEmpty);
    });

    test('a row with no columns is dropped', () {
      const raw =
          '{"schemaVersion":2,"rows":[{"id":"x","columns":[]},{"id":"y","columns":[{"flex":1,"elements":[{"id":"e","type":"total"}]}]}]}';
      final t = ReceiptTemplate.decode(raw);
      expect(t.rows.length, 1);
      expect(t.rows.first.id, 'y');
    });
  });
}
