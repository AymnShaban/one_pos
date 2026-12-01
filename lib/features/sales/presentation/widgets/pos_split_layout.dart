part of '../../sales_imports.dart';

class PosSplitLayout extends StatelessWidget {
  const PosSplitLayout({
    super.key,
    required this.width,
    required this.products,
    required this.basket,
  });

  final double width;
  final Widget products;
  final Widget basket;

  static const double basketFraction = 0.36;
  static const double minBasketWidth = 360;
  static const double maxBasketWidth = 460;

  static bool isSplit(double width) => width >= AppResponsive.posSplitMinWidth;

  static double basketWidthFor(double width) =>
      (width * basketFraction).clamp(minBasketWidth, maxBasketWidth);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: products),
        const VerticalDivider(width: 1, thickness: 1),
        SizedBox(width: basketWidthFor(width), child: basket),
      ],
    );
  }
}
