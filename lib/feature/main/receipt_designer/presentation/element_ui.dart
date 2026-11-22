import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../data/models/receipt_template.dart';

/// Localized display name for an element type (`receipt_designer.element.*`).
String elLabel(ReceiptElementType t) =>
    'receipt_designer.element.${t.name}'.tr();

/// Icon shown for each element type in the editor and property sheet.
IconData elIcon(ReceiptElementType t) {
  switch (t) {
    case ReceiptElementType.companyLogo:
      return Icons.image_outlined;
    case ReceiptElementType.companyName:
      return Icons.storefront_outlined;
    case ReceiptElementType.companyTagline:
      return Icons.short_text;
    case ReceiptElementType.companyAddress:
      return Icons.location_on_outlined;
    case ReceiptElementType.companyPhone:
      return Icons.phone_outlined;
    case ReceiptElementType.companyEmail:
      return Icons.alternate_email;
    case ReceiptElementType.taxNumber:
      return Icons.receipt_long_outlined;
    case ReceiptElementType.commercialReg:
      return Icons.badge_outlined;
    case ReceiptElementType.invoiceTitle:
      return Icons.title;
    case ReceiptElementType.invoiceNumber:
      return Icons.tag;
    case ReceiptElementType.invoiceDateTime:
      return Icons.event_outlined;
    case ReceiptElementType.invoiceType:
      return Icons.category_outlined;
    case ReceiptElementType.branch:
      return Icons.store_mall_directory_outlined;
    case ReceiptElementType.cashier:
      return Icons.point_of_sale_outlined;
    case ReceiptElementType.customer:
      return Icons.person_outline;
    case ReceiptElementType.customerPhone:
      return Icons.phone_iphone_outlined;
    case ReceiptElementType.deliveryAddress:
      return Icons.local_shipping_outlined;
    case ReceiptElementType.paymentMethod:
      return Icons.account_balance_wallet_outlined;
    case ReceiptElementType.orderStatus:
      return Icons.flag_outlined;
    case ReceiptElementType.productsTable:
      return Icons.table_chart_outlined;
    case ReceiptElementType.subtotal:
    case ReceiptElementType.discount:
    case ReceiptElementType.addition:
    case ReceiptElementType.total:
    case ReceiptElementType.paid:
    case ReceiptElementType.remaining:
      return Icons.calculate_outlined;
    case ReceiptElementType.customText:
      return Icons.notes_outlined;
    case ReceiptElementType.divider:
      return Icons.horizontal_rule;
    case ReceiptElementType.spacer:
      return Icons.height;
    case ReceiptElementType.thankYou:
      return Icons.favorite_border;
  }
}
