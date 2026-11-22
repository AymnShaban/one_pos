import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_template.dart';

void main() {
  group('ReceiptTemplate.defaultTemplate', () {
    test('is non-empty and professionally ordered', () {
      final t = ReceiptTemplate.defaultTemplate();
      expect(t.elements, isNotEmpty);
      // Logo/name lead; a products table and a total are present.
      expect(t.elements.first.type, ReceiptElementType.companyLogo);
      expect(
        t.elements.any((e) => e.type == ReceiptElementType.productsTable),
        isTrue,
      );
      expect(t.elements.any((e) => e.type == ReceiptElementType.total), isTrue);
      expect(t.paperWidth, ReceiptPaperWidth.mm80);
    });

    test('honors a requested paper width', () {
      final t = ReceiptTemplate.defaultTemplate(width: ReceiptPaperWidth.mm58);
      expect(t.paperWidth, ReceiptPaperWidth.mm58);
      expect(t.paperWidth.dots, 384);
    });

    test('every element type is localizable (name is stable)', () {
      // Element identity is persisted by enum name; guard the count so a new
      // element type is a conscious, test-updating change.
      // +3 for the Default Invoice: customerPhone, deliveryAddress, orderStatus.
      expect(ReceiptElementType.values.length, 30);
    });
  });

  group('ReceiptTemplate encode/decode', () {
    test('round-trips a template losslessly', () {
      final t = ReceiptTemplate.defaultTemplate().copyWith(
        name: 'Custom',
        paperWidth: ReceiptPaperWidth.mm58,
      );
      final decoded = ReceiptTemplate.decode(t.encode());
      expect(decoded.name, 'Custom');
      expect(decoded.paperWidth, ReceiptPaperWidth.mm58);
      expect(decoded.elements.length, t.elements.length);
      expect(decoded.elements.first.type, t.elements.first.type);
    });

    test('preserves per-element presentation', () {
      const el = ReceiptElement(
        id: 'x',
        type: ReceiptElementType.companyName,
        align: ReceiptAlign.right,
        fontSize: 22,
        bold: true,
        customText: 'hi',
        logoHeight: 100,
        spacing: 3,
      );
      final back = ReceiptElement.fromJson(el.toJson())!;
      expect(back.align, ReceiptAlign.right);
      expect(back.fontSize, 22);
      expect(back.bold, isTrue);
      expect(back.customText, 'hi');
      expect(back.logoHeight, 100);
      expect(back.spacing, 3);
    });

    test('null / empty raw → default template (never throws)', () {
      expect(ReceiptTemplate.decode(null).elements, isNotEmpty);
      expect(ReceiptTemplate.decode('').elements, isNotEmpty);
      expect(ReceiptTemplate.decode('   ').elements, isNotEmpty);
    });

    test('corrupt JSON → default template', () {
      expect(ReceiptTemplate.decode('{not json').elements, isNotEmpty);
      expect(ReceiptTemplate.decode('[]').elements, isNotEmpty);
    });

    test('incompatible schema version → default template', () {
      const raw = '{"schemaVersion":999,"elements":[{"type":"total"}]}';
      final t = ReceiptTemplate.decode(raw);
      // Falls back to the full default, not the single smuggled element.
      expect(t.elements.length, greaterThan(1));
    });

    test('unknown element kinds are dropped safely', () {
      final raw =
          '{"schemaVersion":1,"name":"n","paperWidth":"mm80","elements":'
          '[{"type":"companyName"},{"type":"not_a_real_type"},{"type":"total"}]}';
      final t = ReceiptTemplate.decode(raw);
      expect(t.elements.map((e) => e.type), [
        ReceiptElementType.companyName,
        ReceiptElementType.total,
      ]);
    });

    test('empty element list after parse → default template', () {
      const raw = '{"schemaVersion":1,"elements":[]}';
      expect(ReceiptTemplate.decode(raw).elements.length, greaterThan(1));
    });
  });

  group('ReceiptPaperWidth', () {
    test('maps dots correctly', () {
      expect(ReceiptPaperWidth.mm58.dots, 384);
      expect(ReceiptPaperWidth.mm80.dots, 576);
    });
    test('fromName falls back to mm80', () {
      expect(ReceiptPaperWidth.fromName('mm58'), ReceiptPaperWidth.mm58);
      expect(ReceiptPaperWidth.fromName('garbage'), ReceiptPaperWidth.mm80);
      expect(ReceiptPaperWidth.fromName(null), ReceiptPaperWidth.mm80);
    });
  });
}
