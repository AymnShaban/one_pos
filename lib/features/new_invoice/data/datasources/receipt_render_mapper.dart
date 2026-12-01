part of '../../new_invoice_imports.dart';

class ReceiptRenderMapper {
  const ReceiptRenderMapper._();

  static ReceiptRenderData map(
    InvoiceDetailsModel invoice, {
    required CompanyReceiptConfig company,
    required bool isAr,
  }) {
    final paid = invoice.payWays.fold<double>(0, (s, p) => s + p.localValue);
    final remaining = invoice.finalValue - paid;

    final isReturn =
        invoice.invoiceTypeId != null && invoice.invoiceTypeId != 1;

    return ReceiptRenderData(
      company: company,
      labels: buildReceiptLabels(),
      designLabels: buildDesignReceiptLabels(),
      thankYou: buildThankYouLine(company.name),
      invoiceNo: invoice.invoiceNo.toString(),
      date: _formatDate(invoice.invoiceDate),
      customerPhone: invoice.customerPhone ?? '',
      deliveryAddress: invoice.deliveryAddress ?? '',
      orderStatus: invoice.orderStatus ?? '',
      invoiceTitle: invoice.taxBill
          ? 'receipt_designer.simplified_tax_invoice'.tr()
          : (isReturn
                ? 'receipt_designer.sales_return'.tr()
                : 'receipt_designer.sales_invoice'.tr()),
      invoiceNumber: 'INV-${invoice.invoiceNo.toString().padLeft(6, '0')}',
      dateTime: _formatDateTime(invoice.invoiceDate),
      invoiceType: isReturn
          ? 'receipt_designer.sales_return'.tr()
          : 'receipt_designer.sales'.tr(),
      branch: invoice.companyBranchName ?? '',
      cashier: invoice.createdBy ?? '',
      customer: invoice.customerName ?? '',
      paymentMethod: _paymentMethod(invoice, isAr),
      items: invoice.items
          .map(
            (it) => ReceiptLineItem(
              name: it.displayName(isAr),
              quantity: it.quantity,
              price: it.price,
              discount: it.discount,
              total: it.totalValue,
              unit: it.unitName?.trim() ?? '',
            ),
          )
          .toList(),
      subtotal: invoice.totalValue,
      discount: invoice.totalDiscount,
      addition: invoice.totalAddition,
      total: invoice.finalValue,
      paid: paid,
      remaining: remaining,
      currency: invoice.currencySymbol ?? '',
    );
  }

  static String _paymentMethod(InvoiceDetailsModel invoice, bool isAr) {
    if (invoice.payWays.isEmpty) return '';
    final p = invoice.payWays.first;
    final name = isAr ? p.payWayName : (p.payWayEnName ?? p.payWayName);
    return (name ?? '').trim();
  }

  static String _formatDate(DateTime? date) {
    if (date == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year}';
  }

  static String _formatDateTime(DateTime? date) {
    if (date == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    final d = '${date.year}/${two(date.month)}/${two(date.day)}';
    final t = '${two(date.hour)}:${two(date.minute)}';
    return '$d  $t';
  }
}
