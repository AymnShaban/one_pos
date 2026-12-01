part of '../../new_invoice_imports.dart';

class ReceiptPrintSurface extends StatelessWidget {
  const ReceiptPrintSurface({
    super.key,
    required this.boundaryKey,
    required this.job,
    required this.isAr,
  });

  final GlobalKey boundaryKey;
  final ReceiptPrintJob job;
  final bool isAr;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      top: 0,
      child: Transform.translate(
        offset: const Offset(-100000, 0),
        child: ReceiptCaptureBoundary(
          key: boundaryKey,
          child: TemplateReceiptView(
            template: job.template,
            data: job.data,
            document: job.document,
            isAr: isAr,
            widthDots: job.paper.dots,
          ),
        ),
      ),
    );
  }
}

class ReceiptCaptureBoundary extends SingleChildRenderObjectWidget {
  const ReceiptCaptureBoundary({super.key, super.child});

  @override
  RenderReceiptCaptureBoundary createRenderObject(BuildContext context) =>
      RenderReceiptCaptureBoundary();
}

class RenderReceiptCaptureBoundary extends RenderRepaintBoundary {
  Future<ui.Image> toImageRegion(Rect region, {required double pixelRatio}) {
    assert(!debugNeedsPaint);
    final offsetLayer = layer! as OffsetLayer;
    return offsetLayer.toImage(region, pixelRatio: pixelRatio);
  }
}
