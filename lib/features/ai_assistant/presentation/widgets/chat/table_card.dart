import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../data/models/assistant_ui_result.dart';
import 'chat_ui_support.dart';
import 'result_card_parts.dart';

class TableCard extends StatelessWidget {
  const TableCard({super.key, required this.result, this.maxRows = 8});

  final TableResult result;
  final int maxRows;

  @override
  Widget build(BuildContext context) => ResultCardFrame(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultCardTitle(result: result),
        ResultTableBody(result: result, maxRows: maxRows),
        ResultStatRows(items: result.footer),
      ],
    ),
  );
}

class ResultTableBody extends StatefulWidget {
  const ResultTableBody({
    super.key,
    required this.result,
    required this.maxRows,
  });

  final TableResult result;
  final int maxRows;

  @override
  State<ResultTableBody> createState() => _ResultTableBodyState();
}

class _ResultTableBodyState extends State<ResultTableBody> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final rows = _expanded ? r.rows : r.rows.take(widget.maxRows);
    final columns = r.columnKeys.length;
    final head = AppTextTheme.labelSmall.copyWith(
      color: AppColors.textMuted,
      fontWeight: FontWeight.w700,
    );
    final cell = AppTextTheme.caption.copyWith(color: AppColors.textDark);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Table(
            columnWidths: {
              0: const FlexColumnWidth(2.4),
              for (var i = 1; i < columns; i++) i: const FlexColumnWidth(1.2),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.line)),
                ),
                children: List.generate(
                  columns,
                  (i) => ResultTableCell(
                    text: ChatUi.tr(r.columnKeys[i]),
                    numeric: r.numericColumns.contains(i),
                    style: head,
                  ),
                ),
              ),
              ...rows.map(
                (row) => TableRow(
                  children: List.generate(
                    columns,
                    (i) => ResultTableCell(
                      text: i < row.length ? row[i] : '',
                      numeric: r.numericColumns.contains(i),
                      style: cell,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!_expanded && r.rows.length > widget.maxRows)
          ResultShowMoreButton(
            key: const ValueKey('ai_table_show_more'),
            hidden: r.rows.length - widget.maxRows,
            onPressed: () => setState(() => _expanded = true),
          ),
      ],
    );
  }
}

class ResultTableCell extends StatelessWidget {
  const ResultTableCell({
    super.key,
    required this.text,
    required this.numeric,
    required this.style,
  });

  final String text;
  final bool numeric;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 2.w),
      child: numeric
          ? ChatUi.ltr(text, style, align: TextAlign.end)
          : Text(
              text,
              style: style,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
    );
  }
}
