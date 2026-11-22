import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/company_receipt_config.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_render_data.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_template.dart';

void main() {
  const labels = ReceiptLabels(
    invoiceNumber: 'Invoice No.',
    subtotal: 'Subtotal',
    discount: 'Discount',
    total: 'Total',
    customer: 'Customer',
  );

  group('CompanyReceiptConfig: empty fields are omitted', () {
    test('textFor returns empty string for unset fields', () {
      const c = CompanyReceiptConfig(name: 'Shop');
      expect(c.textFor(ReceiptElementType.companyName), 'Shop');
      expect(c.textFor(ReceiptElementType.companyAddress), '');
      expect(c.textFor(ReceiptElementType.companyPhone), '');
    });

    test('round-trips through JSON', () {
      const c = CompanyReceiptConfig(
        name: 'Shop',
        address: 'Street 1',
        phone: '123',
        taxNumber: 'TAX9',
        logoPath: '/l.png',
      );
      final back = CompanyReceiptConfig.decode(c.encode());
      expect(back.name, 'Shop');
      expect(back.address, 'Street 1');
      expect(back.taxNumber, 'TAX9');
      expect(back.logoPath, '/l.png');
    });

    test('decode of garbage → empty config', () {
      expect(CompanyReceiptConfig.decode('nonsense').name, isEmpty);
      expect(CompanyReceiptConfig.decode(null).name, isEmpty);
    });
  });

  group('ReceiptRenderData: dynamic invoice data + labels', () {
    const data = ReceiptRenderData(
      labels: labels,
      invoiceNumber: 'INV-42',
      customer: 'Jane',
      subtotal: 10,
      discount: 0,
      total: 9.5,
      currency: 'KWD',
    );

    test('labels are prefixed to info/financial values', () {
      expect(
        data.textFor(ReceiptElementType.invoiceNumber),
        'Invoice No.: INV-42',
      );
      expect(data.textFor(ReceiptElementType.customer), 'Customer: Jane');
    });

    test('money is formatted to 2dp with currency', () {
      expect(data.textFor(ReceiptElementType.subtotal), 'Subtotal: 10.00 KWD');
      expect(data.textFor(ReceiptElementType.total), 'Total: 9.50 KWD');
    });

    test('a zero discount/addition renders as empty (hidden)', () {
      expect(data.textFor(ReceiptElementType.discount), '');
    });

    test('missing invoice fields return null (→ hidden)', () {
      const bare = ReceiptRenderData(total: 1);
      expect(bare.textFor(ReceiptElementType.invoiceNumber), isNull);
      expect(bare.textFor(ReceiptElementType.customer), isNull);
      expect(bare.textFor(ReceiptElementType.cashier), isNull);
    });

    test('invoice title is a heading with no label prefix', () {
      const d = ReceiptRenderData(invoiceTitle: 'Tax Invoice', labels: labels);
      expect(d.textFor(ReceiptElementType.invoiceTitle), 'Tax Invoice');
    });

    test('money without currency omits the suffix', () {
      const d = ReceiptRenderData(labels: labels, total: 3);
      expect(d.textFor(ReceiptElementType.total), 'Total: 3.00');
    });

    test('a value with no configured label shows the bare value', () {
      const d = ReceiptRenderData(invoiceNumber: 'INV-7'); // labels default ''
      expect(d.textFor(ReceiptElementType.invoiceNumber), 'INV-7');
    });
  });

  group('ReceiptRenderData.sample', () {
    test('is flagged as sample and carries the company config', () {
      const company = CompanyReceiptConfig(name: 'Preview Co');
      final s = ReceiptRenderData.sample(company, labels: labels);
      expect(s.isSample, isTrue);
      expect(s.company.name, 'Preview Co');
      expect(s.items, isNotEmpty);
    });
  });
}
