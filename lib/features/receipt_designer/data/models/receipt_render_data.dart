import '../../../../core/utils/money_format.dart';
import 'company_receipt_config.dart';
import 'receipt_template.dart';
import 'receipt_render_inputs.dart';

export 'receipt_render_inputs.dart';

part 'receipt_render_fields.dart';

class ReceiptRenderData {
  final CompanyReceiptConfig company;
  final bool isSample;
  final ReceiptLabels labels;

  final ReceiptLabels designLabels;

  final String invoiceTitle;
  final String invoiceNumber;
  final String dateTime;
  final String invoiceType;
  final String branch;
  final String cashier;
  final String customer;
  final String paymentMethod;

  final String invoiceNo;

  final String date;
  final String customerPhone;
  final String deliveryAddress;
  final String orderStatus;

  final String thankYou;

  final List<ReceiptLineItem> items;

  final double subtotal;
  final double discount;
  final double addition;
  final double total;
  final double paid;
  final double remaining;
  final String currency;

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

  String money(double v) => formatMoney(v, currency, decimals: moneyDecimals);

  String amount(double v) => formatAmount(v, decimals: moneyDecimals);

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
