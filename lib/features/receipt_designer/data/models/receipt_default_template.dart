part of 'receipt_template.dart';

ReceiptTemplate _buildDefaultTemplate(ReceiptPaperWidth? width) {
  ReceiptElement e(
    ReceiptElementType t, {
    ReceiptAlign align = ReceiptAlign.right,
    double size = 15,
    bool bold = false,
    double logoHeight = 64,
    int spacing = 1,
    String? id,
  }) => ReceiptElement(
    id: id ?? t.name,
    type: t,
    align: align,
    fontSize: size,
    bold: bold,
    logoHeight: logoHeight,
    spacing: spacing,
  );

  ReceiptElement centered(
    ReceiptElementType t,
    double size, {
    bool bold = false,
  }) => e(t, align: ReceiptAlign.center, size: size, bold: bold);

  final rows = ReceiptTemplate.migrateElements([
    e(
      ReceiptElementType.spacer,
      id: 'spacer_top',
      spacing: ReceiptTemplate.defaultTopGap,
    ),
    e(
      ReceiptElementType.companyLogo,
      align: ReceiptAlign.center,
      logoHeight: ReceiptTemplate.defaultLogoHeight,
    ),
    e(
      ReceiptElementType.spacer,
      id: 'spacer_logo',
      spacing: ReceiptTemplate.defaultLogoGap,
    ),
    centered(ReceiptElementType.companyName, 24, bold: true),
    centered(ReceiptElementType.companyTagline, 14),
    centered(ReceiptElementType.companyAddress, 14),
    centered(ReceiptElementType.companyPhone, 14),
    centered(ReceiptElementType.companyEmail, 14),
    centered(ReceiptElementType.invoiceTitle, 16, bold: true),
    e(ReceiptElementType.divider, id: 'divider_header'),
    e(ReceiptElementType.invoiceNumber),
    e(ReceiptElementType.invoiceDateTime),
    e(ReceiptElementType.spacer, id: 'spacer_customer', spacing: 1),
    e(ReceiptElementType.customer, bold: true),
    e(ReceiptElementType.customerPhone),
    e(ReceiptElementType.deliveryAddress),
  ]);
  rows.add(
    ReceiptRow(
      id: 'row_info_end',
      columns: [
        ReceiptColumn(
          elements: [e(ReceiptElementType.divider, id: 'divider_info')],
        ),
        const ReceiptColumn(),
      ],
    ),
  );
  rows.addAll(
    ReceiptTemplate.migrateElements([
      e(ReceiptElementType.productsTable),
      e(ReceiptElementType.spacer, id: 'spacer_items', spacing: 1),
      e(ReceiptElementType.subtotal),
      e(ReceiptElementType.discount),
      e(ReceiptElementType.addition),
      e(ReceiptElementType.total, size: 22, bold: true),
      e(ReceiptElementType.paid),
      e(ReceiptElementType.remaining),
      e(ReceiptElementType.divider, id: 'divider_totals'),
      e(ReceiptElementType.paymentMethod),
      e(ReceiptElementType.orderStatus),
      centered(ReceiptElementType.thankYou, 15),
    ], offset: 100),
  );

  return ReceiptTemplate(
    name: 'Default',
    paperWidth: width ?? ReceiptPaperWidth.mm80,
    style: ReceiptStyle.modern,
    rows: rows,
    useDefaultLogo: true,
  );
}
