part of '../new_invoice_imports.dart';

/// Turns a captured receipt image into ESC/POS bytes for the saved paper.
/// The [image] must already be [ReceiptPaperWidth.dots] wide (the receipt
/// renderer lays it out at exactly that width).
class ReceiptBuilder {
  const ReceiptBuilder._();

  /// ESC/POS generator paper for a thermal roll; null for sheet paper (A4),
  /// which cannot be sent to a thermal printer.
  static PaperSize? escPosPaper(ReceiptPaperWidth paper) => switch (paper) {
    ReceiptPaperWidth.mm58 => PaperSize.mm58,
    ReceiptPaperWidth.mm72 => PaperSize.mm72,
    ReceiptPaperWidth.mm80 => PaperSize.mm80,
    ReceiptPaperWidth.a4 => null,
  };

  /// Luminance below which a pixel prints as ink for designs that use grey
  /// (the Default Invoice's muted labels and light dividers). esc_pos_utils
  /// thresholds at 127, which would drop those greys from thermal paper.
  static const int greyInkThreshold = 215;

  /// [inkThreshold], when set, pre-binarizes the image so every pixel darker
  /// than it prints black; null keeps the original (classic) behaviour.
  static Future<List<int>> build(
    img.Image image,
    ReceiptPaperWidth paper, {
    int? inkThreshold,
  }) async {
    final escPos = escPosPaper(paper);
    if (escPos == null) {
      throw ArgumentError.value(
          paper, 'paper', 'is not a thermal roll; print it via PDF');
    }
    final profile = await CapabilityProfile.load();
    final generator = Generator(escPos, profile);
    final source = inkThreshold == null ? image : binarize(image, inkThreshold);
    final bytes = <int>[];
    bytes.addAll(generator.imageRaster(source, align: PosAlign.center));
    bytes.addAll(generator.feed(2));
    bytes.addAll(generator.cut());
    return bytes;
  }

  /// Pure black/white copy of [image]: luminance < [threshold] → black.
  /// Transparent pixels are treated as white paper.
  static img.Image binarize(img.Image image, int threshold) {
    final out = img.Image(
      width: image.width,
      height: image.height,
      numChannels: 3,
    );
    for (final p in image) {
      final transparent = p.length > 3 && p.aNormalized < 0.5;
      final ink = !transparent && p.luminance < threshold;
      final v = ink ? 0 : 255;
      out.setPixelRgb(p.x, p.y, v, v, v);
    }
    return out;
  }
}
