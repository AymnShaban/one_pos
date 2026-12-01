enum ReceiptSpacingPreset {
  compact(ReceiptSpacing.compact),
  normal(ReceiptSpacing.normal),
  relaxed(ReceiptSpacing.relaxed);

  const ReceiptSpacingPreset(this.units);
  final int units;

  static ReceiptSpacingPreset? of(int units) {
    for (final p in values) {
      if (p.units == units) return p;
    }
    return null;
  }
}

class ReceiptSpacing {
  const ReceiptSpacing._();

  static const int min = 0;
  static const int max = 24;
  static const int compact = 3;
  static const int normal = 8;
  static const int relaxed = 14;

  static int clamp(int units) => units.clamp(min, max);

  static double factor(int units) => clamp(units) / normal;
}
