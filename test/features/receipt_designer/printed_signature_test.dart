import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_branding.dart';
import 'package:one_pos/features/receipt_designer/presentation/widgets/receipt_signature_block.dart';

void main() {
  test('printed branding names TheOne System, not The One POS', () {
    expect(ReceiptBranding.product, 'TheOne System');
    expect(ReceiptBranding.lines.join(' '), isNot(contains('POS')));
  });

  testWidgets('signature block prints the bilingual label and a line', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 384,
            child: ReceiptSignatureBlock(fontSize: 11, gap: 6),
          ),
        ),
      ),
    );
    expect(find.text(ReceiptBranding.signatureLabel), findsOneWidget);
    expect(ReceiptBranding.signatureLabel, contains('Signature'));
    expect(ReceiptBranding.signatureLabel, contains('التوقيع'));
    expect(tester.takeException(), isNull);
  });
}
