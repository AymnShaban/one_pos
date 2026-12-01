part of '../../../document_printing_imports.dart';

class DocumentTypography {
  const DocumentTypography({
    required this.title,
    required this.heading,
    required this.body,
    required this.small,
    required this.gap,
    required this.padding,
    required this.logoHeight,
  });

  final double title;
  final double heading;
  final double body;
  final double small;
  final double gap;
  final double padding;
  final double logoHeight;

  static const DocumentTypography narrow = DocumentTypography(
    title: 26,
    heading: 21,
    body: 19,
    small: 16,
    gap: 6,
    padding: 6,
    logoHeight: 72,
  );

  static const DocumentTypography roll = DocumentTypography(
    title: 30,
    heading: 23,
    body: 21,
    small: 18,
    gap: 7,
    padding: 10,
    logoHeight: 88,
  );

  static const DocumentTypography page = DocumentTypography(
    title: 40,
    heading: 30,
    body: 24,
    small: 21,
    gap: 10,
    padding: 0,
    logoHeight: 110,
  );

  static DocumentTypography of(ReceiptPaperWidth paper) => switch (paper) {
    ReceiptPaperWidth.mm58 => narrow,
    ReceiptPaperWidth.a4 => page,
    _ => roll,
  };

  TextStyle style(double size, {bool bold = false}) => TextStyle(
    color: Colors.black,
    fontSize: size,
    height: 1.25,
    fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
    decoration: TextDecoration.none,
  );

  TextStyle get bodyStyle => style(body);
  TextStyle get bodyBold => style(body, bold: true);
  TextStyle get smallStyle => style(small);
  TextStyle get headingStyle => style(heading, bold: true);
  TextStyle get titleStyle => style(title, bold: true);
}
