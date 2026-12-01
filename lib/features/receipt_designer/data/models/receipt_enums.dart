enum ReceiptPaperWidth {
  mm58(384, paperWidthMm: 58),
  mm72(512, paperWidthMm: 72),
  mm80(576, paperWidthMm: 80),
  a4(1520, paperWidthMm: 210, pageHeightMm: 297, marginMm: 10);

  const ReceiptPaperWidth(
    this.dots, {
    required this.paperWidthMm,
    this.pageHeightMm,
    this.marginMm = 0,
  });

  static const double dotsPerMm = 8.0;

  final int dots;

  final double paperWidthMm;

  final double? pageHeightMm;

  final double marginMm;

  bool get isRoll => pageHeightMm == null;

  bool get isThermal => isRoll;

  double get contentWidthMm => dots / dotsPerMm;

  double get rasterScale => isRoll ? 1.0 : 1.5;

  String get label => isRoll ? '${paperWidthMm.round()}mm' : 'A4';

  static ReceiptPaperWidth fromName(String? n) => values.firstWhere(
    (e) => e.name == n,
    orElse: () => ReceiptPaperWidth.mm80,
  );
}

enum ReceiptAlign { left, center, right }

enum ReceiptStyle {
  classic,
  modern;

  static ReceiptStyle fromName(String? n) =>
      values.firstWhere((e) => e.name == n, orElse: () => ReceiptStyle.classic);
}

enum ReceiptElementType {
  companyLogo,
  companyName,
  companyTagline,
  companyAddress,
  companyPhone,
  companyEmail,
  taxNumber,
  commercialReg,
  invoiceTitle,
  invoiceNumber,
  invoiceDateTime,
  invoiceType,
  branch,
  cashier,
  customer,
  customerPhone,
  deliveryAddress,
  paymentMethod,
  orderStatus,
  productsTable,
  subtotal,
  discount,
  addition,
  total,
  paid,
  remaining,
  customText,
  divider,
  spacer,
  thankYou,
}

extension ReceiptElementTypeX on ReceiptElementType {
  bool get isCompanyConfig => index <= ReceiptElementType.commercialReg.index;

  bool get isInvoiceField =>
      index >= ReceiptElementType.invoiceTitle.index &&
      index <= ReceiptElementType.orderStatus.index;

  bool get isFinancial =>
      index >= ReceiptElementType.subtotal.index &&
      index <= ReceiptElementType.remaining.index;

  bool get isProducts => this == ReceiptElementType.productsTable;

  bool get isLogo => this == ReceiptElementType.companyLogo;

  bool get hasCustomText =>
      this == ReceiptElementType.customText ||
      this == ReceiptElementType.thankYou;

  bool get isDynamic => isInvoiceField || isFinancial || isProducts;
}
