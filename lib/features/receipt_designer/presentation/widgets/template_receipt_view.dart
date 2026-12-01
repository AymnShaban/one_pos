import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/receipt_render_data.dart';
import '../../data/models/receipt_template.dart';
import '../../data/models/receipt_document.dart';

import 'receipt_dashed_line.dart';
import 'receipt_signature_block.dart';

export 'receipt_dashed_line.dart';

part 'receipt_classic_painter.dart';
part 'receipt_modern_painter.dart';
part 'receipt_modern_summary.dart';
part 'receipt_modern_table.dart';

class TemplateReceiptView extends StatelessWidget {
  final ReceiptTemplate template;
  final ReceiptRenderData data;
  final bool isAr;

  final int? widthDots;

  final ReceiptDocument? document;

  final String? selectedElementId;
  final ValueChanged<String>? onElementTap;

  const TemplateReceiptView({
    super.key,
    required this.template,
    required this.data,
    this.isAr = true,
    this.widthDots,
    this.document,
    this.selectedElementId,
    this.onElementTap,
  });

  ReceiptDocument get resolvedDocument =>
      document ??
      ReceiptDocument.build(template, data, widthDots: widthDots, isAr: isAr);

  @override
  Widget build(BuildContext context) {
    final doc = resolvedDocument;
    final painter = doc.style == ReceiptStyle.modern
        ? _ModernPainter(doc, isAr)
        : _ClassicPainter(doc, isAr);
    final base = (Theme.of(context).textTheme.bodyMedium ?? const TextStyle())
        .copyWith(decoration: TextDecoration.none);
    return DefaultTextStyle(
      style: base,
      child: Directionality(
        textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
        child: Container(
          width: doc.widthDots.toDouble(),
          color: Colors.white,
          padding: painter.pagePadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...doc.rows.map((row) => _row(painter, row)),
              ReceiptSignatureBlock(fontSize: 11, gap: painter.v(6)),
              painter.footer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(_Painter p, ReceiptDocRow row) {
    List<Widget> column(ReceiptDocColumn c) => c.items
        .map(
          (item) => selectableReceiptElement(
            id: item.id,
            selectedId: selectedElementId,
            onTap: onElementTap,
            child: p.item(item),
          ),
        )
        .toList();

    if (!row.isMultiColumn) {
      final children = column(row.columns.first);
      return children.length == 1
          ? children.first
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            );
    }
    final cols = List.generate(
      row.columns.length,
      (i) => [
        if (i > 0) SizedBox(width: p.columnGap),
        Expanded(
          flex: row.columns[i].flex,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: column(row.columns[i]),
          ),
        ),
      ],
    ).expand((w) => w).toList();
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: cols);
  }
}

abstract class _Painter {
  _Painter(this.doc, this.isAr) : s = doc.spacingFactor;

  final ReceiptDocument doc;
  final bool isAr;
  final double s;

  double v(double px) => s == 1 ? px : px * s;

  double lh(double h) {
    if (s == 1) return h;
    final scaled = 1 + (h - 1) * s;
    final floor = h < 1.15 ? h : 1.15;
    return scaled < floor ? floor : scaled;
  }

  EdgeInsets get pagePadding;
  double get columnGap;
  Widget item(ReceiptDocItem item);
  Widget footer();

  TextAlign textAlign(ReceiptAlign a) {
    switch (a) {
      case ReceiptAlign.left:
        return TextAlign.left;
      case ReceiptAlign.right:
        return TextAlign.right;
      case ReceiptAlign.center:
        return TextAlign.center;
    }
  }

  Widget logo(ReceiptDocItem it, double bottom) => Padding(
    padding: EdgeInsets.only(bottom: v(bottom)),
    child: Center(
      child: it.logoAsset.isNotEmpty
          ? Image.asset(
              it.logoAsset,
              height: it.element.logoHeight,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            )
          : Image.file(
              File(it.logoPath),
              height: it.element.logoHeight,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
    ),
  );
}

Widget selectableReceiptElement({
  required String id,
  required String? selectedId,
  required ValueChanged<String>? onTap,
  required Widget child,
}) {
  if (onTap == null) return child;
  final selected = id == selectedId;
  return GestureDetector(
    key: ValueKey('receipt_el_$id'),
    behavior: HitTestBehavior.opaque,
    onTap: () => onTap(id),
    child: Container(
      foregroundDecoration: selected
          ? BoxDecoration(
              color: AppColors.mainAppColor.withValues(alpha: 0.06),
              border: Border.all(color: AppColors.mainAppColor, width: 2),
              borderRadius: BorderRadius.circular(4),
            )
          : null,
      child: child,
    ),
  );
}
