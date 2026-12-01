import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../data/models/assistant_ui_result.dart';
import 'chat_ui_support.dart';
import 'list_row_tile.dart';
import 'result_card_parts.dart';

class ListCard extends StatefulWidget {
  const ListCard({super.key, required this.result, this.initialRows = 5});

  final ListResult result;
  final int initialRows;

  @override
  State<ListCard> createState() => _ListCardState();
}

class _ListCardState extends State<ListCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final rows = widget.result.rows;
    final visibleCount = _expanded
        ? rows.length
        : rows.length.clamp(0, widget.initialRows);
    final hidden = rows.length - visibleCount;
    final total = widget.result.totalCount;
    return ResultCardFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.result.subtitle != null) ...[
            ResultCardTitle(
              result: widget.result,
              subtitle: widget.result.subtitle,
            ),
            const ResultDivider(),
          ],
          ...List.generate(visibleCount, (i) {
            final tile = ResultListRowTile(
              row: rows[i],
              rank: widget.result.ranked ? i + 1 : null,
            );
            if (i == 0) return tile;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [const ResultDivider(), tile],
            );
          }),
          if (hidden > 0) ...[
            const ResultDivider(),
            ResultShowMoreButton(
              key: const ValueKey('ai_card_show_more'),
              hidden: hidden,
              foregroundColor: AppColors.mainAppColor,
              onPressed: () => setState(() => _expanded = true),
            ),
          ],
          if (total != null && total > rows.length)
            ListCardTotalNote(shown: rows.length, total: total),
        ],
      ),
    );
  }
}

class ListCardTotalNote extends StatelessWidget {
  const ListCardTotalNote({
    super.key,
    required this.shown,
    required this.total,
  });

  final int shown;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        ChatUi.tr('ai_assistant.showing_of', {
          'n': '$shown',
          'total': '$total',
        }),
        textAlign: TextAlign.center,
        style: AppTextTheme.labelSmall.copyWith(color: AppColors.textMuted),
      ),
    );
  }
}
