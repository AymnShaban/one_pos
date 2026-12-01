import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/receipt_labels.dart';
import '../../data/models/receipt_render_data.dart';
import '../manager/receipt_designer_bloc.dart';
import 'preview_toolbar.dart';
import 'receipt_paper.dart';
import 'spacing_control.dart';
import 'template_receipt_view.dart';

class DesignerPreviewTab extends StatelessWidget {
  const DesignerPreviewTab({
    super.key,
    required this.zoom,
    required this.onZoom,
  });

  final int zoom;
  final ValueChanged<int> onZoom;

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';
    final bloc = context.read<ReceiptDesignerBloc>();
    return BlocBuilder<ReceiptDesignerBloc, ReceiptDesignerState>(
      buildWhen: (p, c) =>
          p.draft != c.draft ||
          p.company != c.company ||
          p.selectedId != c.selectedId,
      builder: (context, s) {
        final paper = s.draft.paperWidth;
        return Column(
          children: [
            PreviewToolbar(
              paper: paper,
              onPaper: (w) => bloc.add(ReceiptDesignerPaperWidthChanged(w)),
              zoom: zoom,
              onZoom: onZoom,
            ),
            ReceiptSpacingControl(
              units: s.draft.elementSpacing,
              onChanged: (u) =>
                  bloc.add(ReceiptDesignerElementSpacingChanged(u)),
            ),
            Expanded(
              child: ReceiptPreviewStage(
                paper: paper,
                zoom: zoom,
                child: TemplateReceiptView(
                  template: s.draft,
                  data: ReceiptRenderData.sample(
                    s.company,
                    isAr: isAr,
                    labels: buildReceiptLabels(),
                    designLabels: buildDesignReceiptLabels(),
                    thankYou: buildThankYouLine(s.company.name),
                  ),
                  isAr: isAr,
                  widthDots: paper.dots,
                  selectedElementId: s.selectedId,
                  onElementTap: (id) =>
                      bloc.add(ReceiptDesignerElementSelected(id)),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
