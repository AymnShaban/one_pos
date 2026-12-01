abstract final class NumericInput {
  static final RegExp _number = RegExp(r'^-?\d+(\.\d+)?$|^-?\.\d+$');

  static String normalize(String raw) {
    final buf = StringBuffer();
    for (final c in raw.trim().runes) {
      if (c >= 0x0660 && c <= 0x0669) {
        buf.writeCharCode(0x30 + c - 0x0660);
      } else if (c >= 0x06F0 && c <= 0x06F9) {
        buf.writeCharCode(0x30 + c - 0x06F0);
      } else if (c == 0x066B || c == 0x2C) {
        buf.write('.');
      } else if (c == 0x2212) {
        buf.write('-');
      } else {
        buf.writeCharCode(c);
      }
    }
    return buf.toString();
  }

  static double? parse(String raw) {
    final s = normalize(raw);
    if (s.isEmpty || !_number.hasMatch(s)) return null;
    final v = double.tryParse(s);
    if (v == null || !v.isFinite) return null;
    return v;
  }
}
