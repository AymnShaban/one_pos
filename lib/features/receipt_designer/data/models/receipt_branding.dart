import 'receipt_template.dart';

class ReceiptBranding {
  const ReceiptBranding._();

  static const String poweredBy = 'Powered by TheOne';
  static const String product = 'TheOne System';

  static const String signatureLabel = 'Signature / التوقيع';

  static const List<String> lines = [poweredBy, product];

  static bool isValid(ReceiptTemplate template) =>
      template.elements.isNotEmpty &&
      template.schemaVersion == ReceiptTemplate.currentSchemaVersion;

  static ReceiptTemplate enforce(ReceiptTemplate template) => isValid(template)
      ? template
      : ReceiptTemplate.defaultTemplate(width: template.paperWidth);
}
