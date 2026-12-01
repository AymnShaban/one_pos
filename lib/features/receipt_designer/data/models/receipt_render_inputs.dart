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

class ReceiptLineItem {
  final String name;
  final num quantity;
  final double price;
  final double discount;
  final double total;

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
