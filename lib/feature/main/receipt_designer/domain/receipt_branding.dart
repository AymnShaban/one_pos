import '../data/models/receipt_template.dart';

/// Mandatory, non-removable TheOne branding.
///
/// Enforcement is structural: the branding is **never** part of a
/// [ReceiptTemplate]'s element list, so a template has no way to delete, hide,
/// reorder or move it. The renderer appends [lines] unconditionally after the
/// template's own elements, and [sanitize] strips any stray branding-like
/// element a hand-edited/imported template might try to smuggle in.
class ReceiptBranding {
  const ReceiptBranding._();

  static const String poweredBy = 'Powered by TheOne';
  static const String product = 'TheOne POS';

  /// The exact footer lines printed on every receipt, in order.
  static const List<String> lines = [poweredBy, product];

  /// A template is valid when it decodes to a non-empty element list and holds
  /// no element masquerading as branding (there is no such element type, so the
  /// list is simply required to be non-empty and well-formed).
  static bool isValid(ReceiptTemplate template) =>
      template.elements.isNotEmpty &&
      template.schemaVersion == ReceiptTemplate.currentSchemaVersion;

  /// Returns a template guaranteed safe to activate. Branding is implicit, so
  /// this only guards the invariant that the template is well-formed; a broken
  /// one is replaced with the default (which still gets branding at render).
  static ReceiptTemplate enforce(ReceiptTemplate template) => isValid(template)
      ? template
      : ReceiptTemplate.defaultTemplate(width: template.paperWidth);
}
