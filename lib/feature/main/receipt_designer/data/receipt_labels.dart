import 'package:easy_localization/easy_localization.dart';

import 'models/receipt_render_data.dart';

/// Builds the localized [ReceiptLabels] used on the receipt. This is the single
/// source of label text for BOTH the editor preview and the real print path, so
/// the two never drift. Framework-coupled (uses `easy_localization`), unlike the
/// framework-free [ReceiptRenderData] it fills.
ReceiptLabels buildReceiptLabels() => ReceiptLabels(
  invoiceNumber: 'receipt_designer.element.invoiceNumber'.tr(),
  invoiceDateTime: 'receipt_designer.element.invoiceDateTime'.tr(),
  invoiceType: 'receipt_designer.element.invoiceType'.tr(),
  branch: 'receipt_designer.element.branch'.tr(),
  cashier: 'receipt_designer.element.cashier'.tr(),
  customer: 'receipt_designer.element.customer'.tr(),
  customerPhone: 'receipt_designer.element.customerPhone'.tr(),
  deliveryAddress: 'receipt_designer.element.deliveryAddress'.tr(),
  orderStatus: 'receipt_designer.element.orderStatus'.tr(),
  subtotal: 'receipt_designer.element.subtotal'.tr(),
  discount: 'receipt_designer.element.discount'.tr(),
  addition: 'receipt_designer.element.addition'.tr(),
  total: 'receipt_designer.element.total'.tr(),
  paid: 'receipt_designer.element.paid'.tr(),
  remaining: 'receipt_designer.element.remaining'.tr(),
  paymentMethod: 'receipt_designer.element.paymentMethod'.tr(),
  colItem: 'receipt_designer.col.item'.tr(),
  colQty: 'receipt_designer.col.qty'.tr(),
  colPrice: 'receipt_designer.col.price'.tr(),
  colTotal: 'receipt_designer.col.total'.tr(),
);

/// Labels for the Default Invoice ([ReceiptStyle.modern]) — the exact wording
/// of the reference design (`receipt_designer.default_invoice.*`).
ReceiptLabels buildDesignReceiptLabels() {
  String k(String key) => 'receipt_designer.default_invoice.$key'.tr();
  return ReceiptLabels(
    invoiceNumber: k('invoice_number'),
    invoiceDateTime: k('order_date'),
    customer: k('customer'),
    customerPhone: k('phone'),
    deliveryAddress: k('delivery_address'),
    subtotal: k('subtotal'),
    discount: k('discount'),
    addition: k('addition'),
    total: k('total'),
    paid: k('paid'),
    remaining: k('remaining'),
    paymentMethod: k('payment_method'),
    orderStatus: k('status'),
  );
}

/// "Thanks for shopping at {company}" — or the generic line when the company
/// name is not configured.
String buildThankYouLine(String companyName) => companyName.trim().isEmpty
    ? 'receipt_designer.default_invoice.thank_you'.tr()
    : 'receipt_designer.default_invoice.thank_you_named'.tr(
        namedArgs: {'name': companyName.trim()},
      );
