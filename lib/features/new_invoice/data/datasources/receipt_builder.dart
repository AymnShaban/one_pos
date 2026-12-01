part of '../../new_invoice_imports.dart';

class ReceiptBuilder {
  const ReceiptBuilder._();

  static PaperSize? escPosPaper(ReceiptPaperWidth paper) => switch (paper) {
    ReceiptPaperWidth.mm58 => PaperSize.mm58,
    ReceiptPaperWidth.mm72 => PaperSize.mm72,
    ReceiptPaperWidth.mm80 => PaperSize.mm80,
    ReceiptPaperWidth.a4 => null,
  };

  static const int greyInkThreshold = 215;

  static Future<List<int>> build(
    img.Image image,
    ReceiptPaperWidth paper, {
    int? inkThreshold,
  }) async {
    final escPos = escPosPaper(paper);
    if (escPos == null) {
      throw ArgumentError.value(
        paper,
        'paper',
        'is not a thermal roll; print it via PDF',
      );
    }
    return encode(image, escPos, await profile(), inkThreshold: inkThreshold);
  }

  static CapabilityProfile? _profile;

  static Future<CapabilityProfile> profile() async =>
      _profile ??= await CapabilityProfile.load();

  static const int rasterBandRows = 256;

  static List<int> encode(
    img.Image image,
    PaperSize escPos,
    CapabilityProfile profile, {
    int? inkThreshold,
  }) {
    final generator = Generator(escPos, profile);
    final source = inkThreshold == null ? image : binarize(image, inkThreshold);
    final bytes = <int>[];
    for (final band in bands(source.height)) {
      bytes.addAll(
        generator.imageRaster(
          band.$1 == 0 && band.$2 == source.height
              ? source
              : img.copyCrop(
                  source,
                  x: 0,
                  y: band.$1,
                  width: source.width,
                  height: band.$2 - band.$1,
                ),
          align: PosAlign.center,
        ),
      );
    }
    bytes.addAll(generator.feed(2));
    bytes.addAll(generator.cut());
    return bytes;
  }

  @visibleForTesting
  static List<(int, int)> bands(int height, [int rows = rasterBandRows]) => [
    for (var y = 0; y < height; y += rows) (y, math.min(y + rows, height)),
  ];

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
