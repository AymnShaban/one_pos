part of '../../new_invoice_imports.dart';

/// Off-screen render target for [InvoicePrintEngine.rasterize]: the SAME
/// [TemplateReceiptView] the Invoice Designer previews, laid out at the saved
/// paper's width. Must be a direct child of a [Stack].
///
/// It carries no preview-only selection styling, and the mandatory TheOne
/// branding footer is appended inside [TemplateReceiptView], so it cannot be
/// removed by any template.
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
        child: RepaintBoundary(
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
