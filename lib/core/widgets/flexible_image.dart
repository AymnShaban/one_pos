import 'dart:io';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../utils/context_extension.dart';

import 'custom_shimmer.dart';

class FlexibleImage extends StatelessWidget {
  final dynamic source;
  final BorderRadiusGeometry borderRadius;
  final bool isCircular;
  final Widget? placeholder;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final bool isProduct;
  final bool isCategory;

  const FlexibleImage({
    super.key,
    required this.source,
    this.borderRadius = BorderRadius.zero,
    this.isCircular = false,
    this.placeholder,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.isProduct = false,
    this.isCategory = false,
  });

  static bool isNetworkSource(String path) {
    final uri = Uri.tryParse(path);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  static bool _looksLikeFilePath(String path) =>
      path.startsWith('/') || path.startsWith('file:');

  static int? decodeSize(double? logical, double devicePixelRatio) {
    if (logical == null || !logical.isFinite || logical <= 0) return null;
    return (logical * devicePixelRatio).ceil();
  }

  Widget _defaultErrorImage(BuildContext context) {
    return Container(
      key: const ValueKey('flexible_image_fallback'),
      height: height,
      width: width,
      color: context.colorScheme.secondary.withValues(alpha: 0.1),
      alignment: Alignment.center,
      child: Icon(
        isCategory
            ? Icons.category_outlined
            : isProduct
            ? Icons.inventory_2_outlined
            : Icons.image_outlined,
        color: context.colorScheme.secondary.withValues(alpha: 0.45),
        size: _iconSize,
      ),
    );
  }

  double get _iconSize {
    final side = [width, height].whereType<double>().fold<double>(
      double.infinity,
      (a, b) => b < a ? b : a,
    );
    return side.isFinite ? (side * 0.45).clamp(16, 64) : 32;
  }

  Widget _network(BuildContext context, String url) {
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2;
    return CachedNetworkImage(
      imageUrl: url,
      memCacheWidth: decodeSize(width, dpr),
      memCacheHeight: width == null ? decodeSize(height, dpr) : null,
      placeholder: (context, url) =>
          placeholder ?? Center(child: CustomShimmerWidget(height: height)),
      errorWidget: (context, url, error) => _defaultErrorImage(context),
      fit: fit,
    );
  }

  Widget _image(BuildContext context) {
    final src = source;
    if (src is Uint8List) {
      return Image.memory(
        src,
        fit: fit,
        errorBuilder: (context, error, stackTrace) =>
            _defaultErrorImage(context),
      );
    }
    if (src is! String || src.trim().isEmpty) {
      return _defaultErrorImage(context);
    }
    if (isNetworkSource(src)) return _network(context, src);
    if (_looksLikeFilePath(src)) {
      return Image.file(
        File(src.startsWith('file:') ? Uri.parse(src).toFilePath() : src),
        fit: fit,
        errorBuilder: (context, error, stackTrace) =>
            _defaultErrorImage(context),
      );
    }
    if (src.startsWith('assets/')) {
      return Image.asset(
        src,
        fit: fit,
        errorBuilder: (context, error, stackTrace) =>
            _defaultErrorImage(context),
      );
    }
    return _defaultErrorImage(context);
  }

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;
    try {
      imageWidget = _image(context);
    } catch (_) {
      imageWidget = _defaultErrorImage(context);
    }
    return ClipRRect(
      borderRadius: isCircular ? BorderRadius.circular(1000) : borderRadius,
      child: SizedBox(width: width, height: height, child: imageWidget),
    );
  }
}
