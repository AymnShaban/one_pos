import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/item_model.dart';
import '../../theme/app_text_theme.dart';

@immutable
class ProductTileNeeds {
  const ProductTileNeeds({this.unitPicker = false, this.extraPriceLines = 0});

  factory ProductTileNeeds.of(Iterable<ItemModel> items) {
    var picker = false;
    var lines = 0;
    for (final p in items) {
      if (p.units.length > 1) picker = true;
      final mayHaveOffer =
          p.units.isNotEmpty ||
          (p.priceAfterDiscount > 0 && p.priceAfterDiscount != p.price);
      final hasLimit = (p.customerQuantity ?? 0) > 0;
      if (mayHaveOffer && hasLimit) lines = 1;
      if (picker && lines == 1) break;
    }
    return ProductTileNeeds(unitPicker: picker, extraPriceLines: lines);
  }

  final bool unitPicker;
  final int extraPriceLines;
}

@immutable
class ProductTileMetrics {
  const ProductTileMetrics._(this._wScale, this._hScale);

  factory ProductTileMetrics.forWidth(double tileWidth) {
    final tile = tileWidth / designWidth;
    return ProductTileMetrics._(math.min(1.w, tile), math.min(1.h, tile));
  }

  static const double designWidth = 160;

  static const double maxTileWidth = 210;

  static const double imageHeight = 130;
  static const double imageGap = 8;
  static const double nameGap = 4;
  static const double unitGap = 6;
  static const double bottomPadding = 8;
  static const double unitPickerHeight = 28;
  static const double borderWidth = 1;

  final double _wScale;
  final double _hScale;

  double w(double design) => design * _wScale;

  double h(double design) => design * _hScale;

  static TextStyle get nameStyle => TextStyle(
    color: Colors.black,
    fontSize: 13.sp,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  static TextStyle get unitStyle => TextStyle(
    color: Colors.grey.shade600,
    fontSize: 11.sp,
    fontWeight: FontWeight.w400,
  );

  static TextStyle get priceStyle => AppTextTheme.bodyMedium.copyWith(
    color: Colors.black87,
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
  );

  static TextStyle get oldPriceStyle => AppTextTheme.captionBold.copyWith(
    color: Colors.grey,
    decoration: TextDecoration.lineThrough,
  );

  static TextStyle get smallLabelStyle => AppTextTheme.labelSmall9Bold;

  static double tileHeight(
    BuildContext context,
    double tileWidth, {
    ProductTileNeeds needs = const ProductTileNeeds(
      unitPicker: true,
      extraPriceLines: 1,
    ),
  }) {
    final m = ProductTileMetrics.forWidth(tileWidth);
    final base = DefaultTextStyle.of(context).style;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);

    double lines(TextStyle style, int count) {
      final painter = TextPainter(
        text: TextSpan(
          text: List.filled(count, 'Ag').join('\n'),
          style: base.merge(style),
        ),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      final height = painter.height;
      painter.dispose();
      return height;
    }

    final unitRow = needs.unitPicker
        ? math.max(m.h(unitPickerHeight), lines(unitStyle, 1))
        : lines(unitStyle, 1);
    final secondPriceLine = [
      lines(oldPriceStyle, 1),
      lines(smallLabelStyle, 1),
    ].reduce(math.max);

    return 2 * borderWidth +
        m.h(imageHeight) +
        imageGap +
        lines(nameStyle, 2) +
        nameGap +
        unitRow +
        unitGap +
        lines(priceStyle, 1) +
        needs.extraPriceLines * (secondPriceLine + m.h(2)) +
        bottomPadding;
  }
}

class ProductGridSliver extends StatelessWidget {
  const ProductGridSliver({
    super.key,
    required this.items,
    required this.itemBuilder,
  });

  final List<ItemModel> items;
  final IndexedWidgetBuilder itemBuilder;

  static const int minColumns = 2;

  static double get spacing => math.min(12.w, 16);
  static double get horizontalPadding => math.min(16.w, 24);

  static int columnsFor(double width) {
    final fit =
        ((width + spacing) / (ProductTileMetrics.maxTileWidth + spacing))
            .ceil();
    return math.max(minColumns, fit);
  }

  static double tileWidthFor(double width) {
    final columns = columnsFor(width);
    return (width - spacing * (columns - 1)) / columns;
  }

  @override
  Widget build(BuildContext context) {
    final needs = ProductTileNeeds.of(items);
    Object? lastKey;
    Widget? lastGrid;
    return SliverPadding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 8.h,
      ),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.crossAxisExtent;
          final key = (
            width,
            MediaQuery.textScalerOf(context),
            Directionality.of(context),
            DefaultTextStyle.of(context).style,
          );
          if (key == lastKey && lastGrid != null) return lastGrid!;
          lastKey = key;
          return lastGrid = SliverGrid(
            delegate: SliverChildBuilderDelegate(
              itemBuilder,
              childCount: items.length,
            ),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columnsFor(width),
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              mainAxisExtent: ProductTileMetrics.tileHeight(
                context,
                tileWidthFor(width),
                needs: needs,
              ),
            ),
          );
        },
      ),
    );
  }
}
