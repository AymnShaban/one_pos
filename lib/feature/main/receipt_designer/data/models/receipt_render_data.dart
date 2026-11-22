import '../../../../../core/utils/money_format.dart';
import 'company_receipt_config.dart';
import 'receipt_template.dart';

/// Localized labels for the receipt's info/financial rows and the products
/// table header. Kept framework-free (plain strings) so the renderer and the
/// model stay testable; the real values are built from `easy_localization` at
/// the boundary (see `receipt_labels.dart`), and the preview passes the exact
/// same object so what you preview is what prints.
class ReceiptLabels {
  final String invoiceNumber;
  final String invoiceDateTime;
  final String invoiceType;
  final String branch;
  final String cashier;
  final String customer;
  final String customerPhone;
  final String deliveryAddress;
  final String orderStatus;
  final String subtotal;
  final String discount;
  final String addition;
  final String total;
  final String paid;
  final String remaining;
  final String paymentMethod;
  // Products table column headers.
  final String colItem;
  final String colQty;
  final String colPrice;
  final String colTotal;

  const ReceiptLabels({
    this.invoiceNumber = '',
    this.invoiceDateTime = '',
    this.invoiceType = '',
    this.branch = '',
    this.cashier = '',
    this.customer = '',
    this.customerPhone = '',
    this.deliveryAddress = '',
    this.orderStatus = '',
    this.subtotal = '',
    this.discount = '',
    this.addition = '',
    this.total = '',
    this.paid = '',
    this.remaining = '',
    this.paymentMethod = '',
    this.colItem = '',
    this.colQty = '',
    this.colPrice = '',
    this.colTotal = '',
  });
}

/// One product row on the receipt.
class ReceiptLineItem {
  final String name;
  final num quantity;
  final double price;
  final double discount;
  final double total;

  /// Sales unit (e.g. "علبة"); empty when the invoice line has none.
  final String unit;

  const ReceiptLineItem({
    required this.name,
    required this.quantity,
    required this.price,
    this.discount = 0,
    required this.total,
    this.unit = '',
  });
}

/// The fully-resolved data a receipt renders from: the company's own config
/// plus the invoice's REAL values. [isSample] is true only for editor preview
/// (example invoice data); it is NEVER true on the actual print path.
///
/// The invoice→[ReceiptRenderData] mapping lives at the print integration
/// boundary (where `InvoiceDetailsModel` is visible); this holder stays
/// framework/feature-free so it is trivially testable.
class ReceiptRenderData {
  final CompanyReceiptConfig company;
  final bool isSample;
  final ReceiptLabels labels;

  /// Labels used by [ReceiptStyle.modern] (the Default Invoice wording, e.g.
  /// "تاريخ الطلبيه", "السعر النهائى"). Each empty field falls back to [labels].
  final ReceiptLabels designLabels;

  final String invoiceTitle;
  final String invoiceNumber;
  final String dateTime;
  final String invoiceType;
  final String branch;
  final String cashier;
  final String customer;
  final String paymentMethod;

  /// Plain invoice number as stored (e.g. "10316"); [invoiceNumber] is the
  /// classic formatted one ("INV-010316").
  final String invoiceNo;

  /// Date only, dd/MM/yyyy — the Default Invoice shows the order date only.
  final String date;
  final String customerPhone;
  final String deliveryAddress;
  final String orderStatus;

  /// Thank-you line used by [ReceiptStyle.modern] when a thank-you element has
  /// no custom text (e.g. `شكراً لتسوقك من {company}`).
  final String thankYou;

  final List<ReceiptLineItem> items;

  final double subtotal;
  final double discount;
  final double addition;
  final double total;
  final double paid;
  final double remaining;
  final String currency;

  /// Decimal places for money on this receipt (the receipt has always used 2;
  /// override here if a currency setting supplies another value).
  final int moneyDecimals;

  const ReceiptRenderData({
    this.company = CompanyReceiptConfig.empty,
    this.isSample = false,
    this.labels = const ReceiptLabels(),
    this.designLabels = const ReceiptLabels(),
    this.invoiceTitle = '',
    this.invoiceNumber = '',
    this.dateTime = '',
    this.invoiceType = '',
    this.branch = '',
    this.cashier = '',
    this.customer = '',
    this.paymentMethod = '',
    this.invoiceNo = '',
    this.date = '',
    this.customerPhone = '',
    this.deliveryAddress = '',
    this.orderStatus = '',
    this.thankYou = '',
    this.items = const [],
    this.subtotal = 0,
    this.discount = 0,
    this.addition = 0,
    this.total = 0,
    this.paid = 0,
    this.remaining = 0,
    this.currency = '',
    this.moneyDecimals = kReceiptMoneyDecimals,
  });

  /// "amount currency" via THE central formatter ([formatMoney]); the
  /// currency is always AFTER the amount.
  String money(double v) =>
      formatMoney(v, currency, decimals: moneyDecimals);

  /// The bare amount, formatted like [money] (no currency).
  String amount(double v) => formatAmount(v, decimals: moneyDecimals);

  /// Prefixes a localized label when one is configured; otherwise shows the
  /// bare value (so a missing label never yields a dangling "`: value`").
  String _labeled(String label, String value) =>
      label.trim().isEmpty ? value : '$label: $value';

  /// Text for a dynamic (invoice/financial) element, or null when there is no
  /// value to show (→ the element is hidden). Money is formatted to 2 dp and
  /// info/financial rows carry their localized label. Used by
  /// [ReceiptStyle.classic].
  String? textFor(ReceiptElementType type) {
    switch (type) {
      case ReceiptElementType.invoiceTitle:
        return invoiceTitle; // heading — no label prefix
      case ReceiptElementType.invoiceNumber:
        return invoiceNumber.isEmpty
            ? null
            : _labeled(labels.invoiceNumber, invoiceNumber);
      case ReceiptElementType.invoiceDateTime:
        return dateTime.isEmpty
            ? null
            : _labeled(labels.invoiceDateTime, dateTime);
      case ReceiptElementType.invoiceType:
        return invoiceType.isEmpty
            ? null
            : _labeled(labels.invoiceType, invoiceType);
      case ReceiptElementType.branch:
        return branch.isEmpty ? null : _labeled(labels.branch, branch);
      case ReceiptElementType.cashier:
        return cashier.isEmpty ? null : _labeled(labels.cashier, cashier);
      case ReceiptElementType.customer:
        return customer.isEmpty ? null : _labeled(labels.customer, customer);
      case ReceiptElementType.customerPhone:
        return customerPhone.isEmpty
            ? null
            : _labeled(labels.customerPhone, customerPhone);
      case ReceiptElementType.deliveryAddress:
        return deliveryAddress.isEmpty
            ? null
            : _labeled(labels.deliveryAddress, deliveryAddress);
      case ReceiptElementType.orderStatus:
        return orderStatus.isEmpty
            ? null
            : _labeled(labels.orderStatus, orderStatus);
      case ReceiptElementType.subtotal:
        return _labeled(labels.subtotal, money(subtotal));
      case ReceiptElementType.discount:
        return discount == 0 ? '' : _labeled(labels.discount, money(discount));
      case ReceiptElementType.addition:
        return addition == 0 ? '' : _labeled(labels.addition, money(addition));
      case ReceiptElementType.total:
        return _labeled(labels.total, money(total));
      case ReceiptElementType.paid:
        return _labeled(labels.paid, money(paid));
      case ReceiptElementType.remaining:
        return _labeled(labels.remaining, money(remaining));
      case ReceiptElementType.paymentMethod:
        return paymentMethod.isEmpty
            ? null
            : _labeled(labels.paymentMethod, paymentMethod);
      default:
        return null;
    }
  }

  /// Label + value for a [ReceiptStyle.classic] key/value line, or null when
  /// hidden. Same values and hide rules as [textFor] (zero discount/addition
  /// hidden; remaining always shown), just not joined into one string.
  ({String label, String value})? classicPairFor(ReceiptElementType type) {
    ({String label, String value})? pair(String label, String value) =>
        value.trim().isEmpty ? null : (label: label, value: value);
    switch (type) {
      case ReceiptElementType.invoiceNumber:
        return pair(labels.invoiceNumber, invoiceNumber);
      case ReceiptElementType.invoiceDateTime:
        return pair(labels.invoiceDateTime, dateTime);
      case ReceiptElementType.invoiceType:
        return pair(labels.invoiceType, invoiceType);
      case ReceiptElementType.branch:
        return pair(labels.branch, branch);
      case ReceiptElementType.cashier:
        return pair(labels.cashier, cashier);
      case ReceiptElementType.customer:
        return pair(labels.customer, customer);
      case ReceiptElementType.customerPhone:
        return pair(labels.customerPhone, customerPhone);
      case ReceiptElementType.deliveryAddress:
        return pair(labels.deliveryAddress, deliveryAddress);
      case ReceiptElementType.orderStatus:
        return pair(labels.orderStatus, orderStatus);
      case ReceiptElementType.paymentMethod:
        return pair(labels.paymentMethod, paymentMethod);
      case ReceiptElementType.subtotal:
        return pair(labels.subtotal, money(subtotal));
      case ReceiptElementType.discount:
        return discount == 0 ? null : pair(labels.discount, money(discount));
      case ReceiptElementType.addition:
        return addition == 0 ? null : pair(labels.addition, money(addition));
      case ReceiptElementType.total:
        return pair(labels.total, money(total));
      case ReceiptElementType.paid:
        return pair(labels.paid, money(paid));
      case ReceiptElementType.remaining:
        return pair(labels.remaining, money(remaining));
      default:
        return null;
    }
  }

  /// Label + value pair for [ReceiptStyle.modern]'s split rows, or null when
  /// the element has no value (→ hidden). Zero discount / addition / remaining
  /// are hidden, as they are absent from the reference design.
  ({String label, String value})? splitFor(ReceiptElementType type) {
    String l(String design, String classic) =>
        design.trim().isNotEmpty ? design : classic;
    ({String label, String value})? pair(String label, String value) =>
        value.trim().isEmpty ? null : (label: label, value: value);

    final d = designLabels;
    switch (type) {
      case ReceiptElementType.invoiceNumber:
        return pair(
          l(d.invoiceNumber, labels.invoiceNumber),
          invoiceNo.isNotEmpty ? invoiceNo : invoiceNumber,
        );
      case ReceiptElementType.invoiceDateTime:
        return pair(
          l(d.invoiceDateTime, labels.invoiceDateTime),
          date.isNotEmpty ? date : dateTime,
        );
      case ReceiptElementType.invoiceType:
        return pair(l(d.invoiceType, labels.invoiceType), invoiceType);
      case ReceiptElementType.branch:
        return pair(l(d.branch, labels.branch), branch);
      case ReceiptElementType.cashier:
        return pair(l(d.cashier, labels.cashier), cashier);
      case ReceiptElementType.customer:
        return pair(l(d.customer, labels.customer), customer);
      case ReceiptElementType.customerPhone:
        return pair(l(d.customerPhone, labels.customerPhone), customerPhone);
      case ReceiptElementType.deliveryAddress:
        return pair(
          l(d.deliveryAddress, labels.deliveryAddress),
          deliveryAddress,
        );
      case ReceiptElementType.paymentMethod:
        return pair(l(d.paymentMethod, labels.paymentMethod), paymentMethod);
      case ReceiptElementType.orderStatus:
        return pair(l(d.orderStatus, labels.orderStatus), orderStatus);
      case ReceiptElementType.subtotal:
        return pair(l(d.subtotal, labels.subtotal), money(subtotal));
      case ReceiptElementType.discount:
        return discount == 0
            ? null
            : pair(l(d.discount, labels.discount), money(discount));
      case ReceiptElementType.addition:
        return addition == 0
            ? null
            : pair(l(d.addition, labels.addition), money(addition));
      case ReceiptElementType.total:
        return pair(l(d.total, labels.total), money(total));
      case ReceiptElementType.paid:
        return pair(l(d.paid, labels.paid), money(paid));
      case ReceiptElementType.remaining:
        return remaining.abs() < 0.005
            ? null
            : pair(l(d.remaining, labels.remaining), money(remaining));
      default:
        return null;
    }
  }

  /// Example data for the editor preview, clearly flagged [isSample]. Uses the
  /// company's REAL config so the header looks exactly as it will when printed,
  /// and the SAME [labels] the print path uses so the preview is faithful.
  factory ReceiptRenderData.sample(
    CompanyReceiptConfig company, {
    bool isAr = true,
    ReceiptLabels labels = const ReceiptLabels(),
    ReceiptLabels designLabels = const ReceiptLabels(),
    String thankYou = '',
  }) {
    return ReceiptRenderData(
      company: company,
      isSample: true,
      labels: labels,
      designLabels: designLabels,
      thankYou: thankYou,
      invoiceTitle: isAr ? 'فاتورة ضريبية مبسطة' : 'Simplified Tax Invoice',
      invoiceNumber: 'INV-000123',
      invoiceNo: '123',
      dateTime: '2026-11-17  10:45',
      date: '17/11/2026',
      invoiceType: isAr ? 'مبيعات' : 'Sales',
      branch: isAr ? 'الفرع الرئيسي' : 'Main Branch',
      cashier: isAr ? 'أحمد' : 'Ahmed',
      customer: isAr ? 'عميل نقدي' : 'Cash Customer',
      customerPhone: '0500000000',
      deliveryAddress: isAr ? 'الشارع الرئيسي، المدينة' : 'Main Street, City',
      orderStatus: isAr ? 'تم التسليم' : 'Delivered',
      paymentMethod: isAr ? 'نقدي' : 'Cash',
      items: [
        ReceiptLineItem(
          name: isAr ? 'أرز بسمتي' : 'Basmati Rice',
          quantity: 2,
          price: 3.500,
          total: 7.000,
          unit: isAr ? 'كيس' : 'Bag',
        ),
        ReceiptLineItem(
          name: isAr ? 'زيت عباد الشمس' : 'Sunflower Oil',
          quantity: 1,
          price: 2.250,
          discount: 0.250,
          total: 2.000,
          unit: isAr ? 'زجاجة' : 'Bottle',
        ),
      ],
      subtotal: 9.250,
      discount: 0.250,
      addition: 0,
      total: 9.000,
      paid: 10.000,
      remaining: -1.000,
      currency: isAr ? 'د.ك' : 'KWD',
    );
  }
}
