import 'dart:isolate';

import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:one_pos/features/new_invoice/new_invoice_imports.dart';

List<(int, int)> _blocks(List<int> bytes) {
  final out = <(int, int)>[];
  var i = 0;
  while (i + 7 < bytes.length) {
    if (bytes[i] == 0x1D && bytes[i + 1] == 0x76 && bytes[i + 2] == 0x30) {
      final wBytes = bytes[i + 4] | (bytes[i + 5] << 8);
      final h = bytes[i + 6] | (bytes[i + 7] << 8);
      out.add((wBytes * 8, h));
      i += 8 + wBytes * h;
    } else {
      i++;
    }
  }
  return out;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bands cover every row exactly once', () {
    expect(ReceiptBuilder.bands(0), isEmpty);
    expect(ReceiptBuilder.bands(100), [(0, 100)]);
    expect(ReceiptBuilder.bands(256), [(0, 256)]);
    expect(ReceiptBuilder.bands(600), [(0, 256), (256, 512), (512, 600)]);
  });

  test('a long receipt is encoded as bands summing to the full height, in a '
      'background isolate', () async {
    final image = img.Image(width: 576, height: 1500, numChannels: 3)
      ..clear(img.ColorRgb8(255, 255, 255));
    img.fillRect(
      image,
      x1: 0,
      y1: 700,
      x2: 575,
      y2: 720,
      color: img.ColorRgb8(0, 0, 0),
    );
    final profile = await ReceiptBuilder.profile();

    final bytes = await Isolate.run(
      () => ReceiptBuilder.encode(
        image,
        PaperSize.mm80,
        profile,
        inkThreshold: ReceiptBuilder.greyInkThreshold,
      ),
    );
    final blocks = _blocks(bytes);
    expect(blocks.length, 6);
    expect(blocks.every((b) => b.$1 == 576), isTrue);
    expect(blocks.fold<int>(0, (s, b) => s + b.$2), 1500);
  });

  test('a short receipt is still one block (unchanged output)', () async {
    final image = img.Image(width: 384, height: 120, numChannels: 3)
      ..clear(img.ColorRgb8(255, 255, 255));
    final bytes = ReceiptBuilder.encode(
      image,
      PaperSize.mm58,
      await ReceiptBuilder.profile(),
    );
    expect(_blocks(bytes), [(384, 120)]);
  });
}
