import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_branding.dart';

void main() {
  group('Protected TheOne branding', () {
    test('exposes the mandatory footer lines', () {
      expect(ReceiptBranding.poweredBy, 'Powered by TheOne');
      expect(ReceiptBranding.lines, contains(ReceiptBranding.poweredBy));
      expect(ReceiptBranding.lines, isNotEmpty);
    });

    test(
      'is structurally un-removable: no element type represents branding',
      () {
        for (final t in ReceiptElementType.values) {
          final n = t.name.toLowerCase();
          expect(n.contains('brand'), isFalse);
          expect(n.contains('theone'), isFalse);
          expect(n.contains('powered'), isFalse);
        }
      },
    );

    test('enforce() replaces an invalid (empty) template with the default', () {
      const empty = ReceiptTemplate(rows: []);
      final safe = ReceiptBranding.enforce(empty);
      expect(ReceiptBranding.isValid(safe), isTrue);
      expect(safe.elements, isNotEmpty);
    });

    test('enforce() preserves a valid template and its paper width', () {
      final t = ReceiptTemplate.defaultTemplate(width: ReceiptPaperWidth.mm58);
      final safe = ReceiptBranding.enforce(t);
      expect(safe.elements.length, t.elements.length);
      expect(safe.paperWidth, ReceiptPaperWidth.mm58);
    });

    test('a wrong schema version is treated as invalid', () {
      const bad = ReceiptTemplate(schemaVersion: 999, rows: []);
      expect(ReceiptBranding.isValid(bad), isFalse);
    });
  });
}
