part of '../../new_invoice_imports.dart';

class ReceiptRaster {
  const ReceiptRaster({
    required this.png,
    required this.widthPx,
    required this.heightPx,
  });

  final Uint8List png;
  final int widthPx;
  final int heightPx;
}

@visibleForTesting
Future<Uint8List> systemPrintBytes(
  ReceiptRaster raster,
  ReceiptPaperWidth paper,
) async => (await InvoicePrintEngine.pdf(raster, paper)).bytes;

class _BandStitcher {
  _BandStitcher._(this._isolate, this._toWorker, this._fromWorker);

  final Isolate _isolate;
  final SendPort _toWorker;
  final ReceivePort _fromWorker;

  static Future<_BandStitcher> start(int width, int height) async {
    final fromWorker = ReceivePort();
    final isolate = await Isolate.spawn(_main, (
      fromWorker.sendPort,
      width,
      height,
    ));
    final replies = fromWorker.asBroadcastStream();
    final toWorker = await replies.first as SendPort;
    return _BandStitcher._(isolate, toWorker, fromWorker).._replies = replies;
  }

  late final Stream<dynamic> _replies;

  void add({
    required int top,
    required int rows,
    required int srcWidth,
    required TransferableTypedData pixels,
  }) => _toWorker.send((top, rows, srcWidth, pixels));

  Future<Uint8List> finish() async {
    _toWorker.send(null);
    final reply = await _replies.first;
    return (reply as TransferableTypedData).materialize().asUint8List();
  }

  void close() {
    _fromWorker.close();
    _isolate.kill(priority: Isolate.immediate);
  }

  static void _main((SendPort, int, int) args) {
    final (reply, width, height) = args;
    final inbox = ReceivePort();
    reply.send(inbox.sendPort);
    final rgba = Uint8List(width * height * 4);
    inbox.listen((message) {
      if (message == null) {
        final png = img.encodePng(
          img.Image.fromBytes(
            width: width,
            height: height,
            bytes: rgba.buffer,
            numChannels: 4,
          ),
          level: 1,
        );
        reply.send(TransferableTypedData.fromList([png]));
        inbox.close();
        return;
      }
      final (top, rows, srcWidth, pixels) =
          message as (int, int, int, TransferableTypedData);
      final src = pixels.materialize().asUint8List();
      final copyBytes = math.min(width, srcWidth) * 4;
      for (var r = 0; r < rows && top + r < height; r++) {
        final dst = (top + r) * width * 4;
        rgba.setRange(dst, dst + copyBytes, src, r * srcWidth * 4);
      }
    });
  }
}
