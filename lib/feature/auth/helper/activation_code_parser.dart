/// Parses and normalizes an activation code from **untrusted** input such as a
/// scanned barcode payload or the contents of an NFC tag.
///
/// The manual activation form expects four 4-character groups
/// (e.g. `7283-9D98-F38D-43SA`). This extracts exactly 16 alphanumeric
/// characters from the raw text and re-groups them into that canonical format,
/// so every activation method submits the same code shape to the backend.
///
/// Returns `null` when the input does not contain a valid 16-character code.
///
/// Security: producing a candidate string here is **not** activation. The
/// returned code is only placed into the manual field; it must still be
/// submitted through the existing backend activation validation.
String? parseActivationCode(String raw) {
  final cleaned = raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  if (cleaned.length != 16) return null;
  return '${cleaned.substring(0, 4)}-'
      '${cleaned.substring(4, 8)}-'
      '${cleaned.substring(8, 12)}-'
      '${cleaned.substring(12, 16)}';
}
