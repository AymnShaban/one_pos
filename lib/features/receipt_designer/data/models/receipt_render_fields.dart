part of 'receipt_render_data.dart';

extension ReceiptRenderFields on ReceiptRenderData {
  String _labeled(String label, String value) =>
      label.trim().isEmpty ? value : '$label: $value';

  String? textFor(ReceiptElementType type) {
    switch (type) {
      case ReceiptElementType.invoiceTitle:
        return invoiceTitle;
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
}
