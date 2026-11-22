import 'dart:convert';

import 'receipt_template.dart';

/// Company-authored header information for the receipt. The backend does NOT
/// return address / phone / email / tax / logo, so the company fills these in
/// once and they are stored locally (per company). Empty fields are never
/// printed — nothing is fabricated.
class CompanyReceiptConfig {
  final String name;
  final String tagline;
  final String address;
  final String phone;
  final String email;
  final String taxNumber;
  final String commercialReg;
  final String logoPath; // local file path chosen via image_picker

  const CompanyReceiptConfig({
    this.name = '',
    this.tagline = '',
    this.address = '',
    this.phone = '',
    this.email = '',
    this.taxNumber = '',
    this.commercialReg = '',
    this.logoPath = '',
  });

  static const CompanyReceiptConfig empty = CompanyReceiptConfig();

  CompanyReceiptConfig copyWith({
    String? name,
    String? tagline,
    String? address,
    String? phone,
    String? email,
    String? taxNumber,
    String? commercialReg,
    String? logoPath,
  }) => CompanyReceiptConfig(
    name: name ?? this.name,
    tagline: tagline ?? this.tagline,
    address: address ?? this.address,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    taxNumber: taxNumber ?? this.taxNumber,
    commercialReg: commercialReg ?? this.commercialReg,
    logoPath: logoPath ?? this.logoPath,
  );

  /// Text value for a company element type, or null/empty when unset (→ hidden).
  String? textFor(ReceiptElementType type) {
    switch (type) {
      case ReceiptElementType.companyName:
        return name;
      case ReceiptElementType.companyTagline:
        return tagline;
      case ReceiptElementType.companyAddress:
        return address;
      case ReceiptElementType.companyPhone:
        return phone;
      case ReceiptElementType.companyEmail:
        return email;
      case ReceiptElementType.taxNumber:
        return taxNumber.isEmpty ? '' : taxNumber;
      case ReceiptElementType.commercialReg:
        return commercialReg;
      default:
        return null;
    }
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'tagline': tagline,
    'address': address,
    'phone': phone,
    'email': email,
    'taxNumber': taxNumber,
    'commercialReg': commercialReg,
    'logoPath': logoPath,
  };

  String encode() => jsonEncode(toJson());

  static CompanyReceiptConfig decode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return empty;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return CompanyReceiptConfig(
        name: j['name']?.toString() ?? '',
        tagline: j['tagline']?.toString() ?? '',
        address: j['address']?.toString() ?? '',
        phone: j['phone']?.toString() ?? '',
        email: j['email']?.toString() ?? '',
        taxNumber: j['taxNumber']?.toString() ?? '',
        commercialReg: j['commercialReg']?.toString() ?? '',
        logoPath: j['logoPath']?.toString() ?? '',
      );
    } catch (_) {
      return empty;
    }
  }
}
