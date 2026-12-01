import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:one_pos/features/document_printing/document_printing_imports.dart';

Uint8List _denseReport(int width, int height, {int channels = 3}) {
  final image = img.Image(width: width, height: height, numChannels: channels);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x += 8) {
      final c = (x * 7 + y * 13) % 200;
      img.fillRect(
        image,
        x1: x,
        y1: y,
        x2: x + 7,
        y2: y,
        color: channels == 4
            ? img.ColorRgba8(c, 40, 90, 255)
            : img.ColorRgb8(c, 40, 90),
      );
    }
  }
  return Uint8List.fromList(img.encodePng(image));
}

String _withoutDocumentId(Uint8List pdf) =>
    latin1.decode(pdf).replaceAll(RegExp(r'/ID\s*\[[^\]]*\]'), '/ID[]');

class _CountingDecoder {
  int calls = 0;

  img.Image? call(Uint8List bytes) {
    calls++;
    final image = img.decodePng(bytes);
    bytes.fillRange(0, bytes.length, 0);
    return image;
  }
}

void main() {
  group('long report PDF decodes the raster once', () {
    for (final (name, w, h) in const [
      ('multi page', 760, 4200),
      ('single page', 760, 300),
    ]) {
      test('$name: one decode and no second read of the bytes', () async {
        final decoder = _CountingDecoder();
        final pdf = await DocumentPdfBuilder.buildSync(
          _denseReport(w, h),
          w,
          h,
          ReceiptPaperWidth.a4,
          decoder: decoder.call,
        );
        expect(decoder.calls, 1);
        expect(pdf.bytes, isNotEmpty);
        if (h > 1000) expect(pdf.pageCount, greaterThan(1));
      });
    }

    for (final channels in const [3, 4]) {
      test(
        'output is identical to the bytes-based image path ($channels ch)',
        () async {
          final png = _denseReport(760, 4200, channels: channels);
          final reused = await DocumentPdfBuilder.buildSync(
            Uint8List.fromList(png),
            760,
            4200,
            ReceiptPaperWidth.a4,
          );
          final legacy = await DocumentPdfBuilder.buildSync(
            Uint8List.fromList(png),
            760,
            4200,
            ReceiptPaperWidth.a4,
            decoder: (_) => null,
          );
          expect(reused.pageCount, legacy.pageCount);
          expect(reused.pageCount, greaterThan(1));
          expect(
            _withoutDocumentId(reused.bytes),
            _withoutDocumentId(legacy.bytes),
          );
        },
      );
    }

    test('bytes that are not an image still fail the same way', () {
      expect(
        DocumentPdfBuilder.buildSync(
          Uint8List.fromList(List.filled(8, 7)),
          100,
          9000,
          ReceiptPaperWidth.a4,
        ),
        throwsA(
          isA<Exception>().having(
            (e) => '$e',
            'message',
            contains('Unable to guess the image type'),
          ),
        ),
      );
    });

    test('a truncated PNG still fails when the PDF is saved', () {
      final good = _denseReport(200, 3000);
      expect(
        DocumentPdfBuilder.buildSync(
          Uint8List.fromList(good.sublist(0, good.length ~/ 2)),
          200,
          3000,
          ReceiptPaperWidth.a4,
        ),
        throwsA(isA<Exception>()),
      );
    });
  });
}
