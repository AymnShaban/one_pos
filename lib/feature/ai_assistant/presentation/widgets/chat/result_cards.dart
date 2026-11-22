import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../domain/assistant_ui_result.dart';
import 'chat_ui_support.dart';

/// Renders any [AssistantUiResult] with the matching card. A rendering
/// problem falls back to a plain message — the chat never crashes.
class AssistantResultCard extends StatelessWidget {
  const AssistantResultCard({super.key, required this.result});

  final AssistantUiResult result;

  @override
  Widget build(BuildContext context) {
    return switch (result) {
      final StatsResult r => StatsCard(result: r),
      final ListResult r => ListCard(result: r),
      final TableResult r => TableCard(result: r),
      final EntityResult r => EntityCard(result: r),
      final EmptyResult r => EmptyCard(result: r),
    };
  }
}

/// Rounded, bordered container shared by every card.
class _CardFrame extends StatelessWidget {
  const _CardFrame({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.whiteColor,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.line),
    ),
    child: child,
  );
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.result, {this.subtitle});

  final AssistantUiResult result;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.fromSTEB(14.w, 10.h, 14.w, 6.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ChatUi.tr(result.titleKey, result.titleArgs),
          style: AppTextTheme.captionBold.copyWith(color: AppColors.textDark),
        ),
        if (subtitle != null)
          ChatUi.ltr(
            subtitle!,
            AppTextTheme.labelSmall.copyWith(color: AppColors.textMuted),
          ),
      ],
    ),
  );
}

/// Key figures; the emphasized one is the grand number.
class StatsCard extends StatelessWidget {
  const StatsCard({super.key, required this.result});

  final StatsResult result;

  @override
  Widget build(BuildContext context) {
    final grand = result.items.where((i) => i.emphasized).toList();
    final rest = result.items.where((i) => !i.emphasized).toList();
    return _CardFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(result, subtitle: result.subtitle),
          for (final g in grand)
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(14.w, 0, 14.w, 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ChatUi.tr(g.labelKey),
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  ChatUi.ltr(
                    g.value,
                    AppTextTheme.titleSmallBold.copyWith(
                      color: g.tone == ResultTone.danger
                          ? AppColors.red
                          : AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
          for (var i = 0; i < rest.length; i++) ...[
            const Divider(height: 1, thickness: 1, color: AppColors.line),
            _KeyValueRow(item: rest[i]),
          ],
        ],
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({required this.item});

  final StatItem item;

  @override
  Widget build(BuildContext context) {
    final color = switch (item.tone) {
      ResultTone.danger => AppColors.red,
      ResultTone.success => AppColors.green,
      _ => AppColors.textDark,
    };
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              ChatUi.tr(item.labelKey),
              style: AppTextTheme.caption.copyWith(color: AppColors.textMuted),
            ),
          ),
          SizedBox(width: 8.w),
          Flexible(
            child: ChatUi.ltr(
              item.value,
              (item.emphasized
                      ? AppTextTheme.body2Bold
                      : AppTextTheme.captionBold)
                  .copyWith(color: color),
              align: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

/// List with icon tiles, subtitles and a trailing value or badge.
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
    final visible = _expanded ? rows : rows.take(widget.initialRows).toList();
    final hidden = rows.length - visible.length;
    return _CardFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < visible.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, thickness: 1, color: AppColors.line),
            _ListRowTile(
              row: visible[i],
              rank: widget.result.ranked ? i + 1 : null,
            ),
          ],
          if (hidden > 0) ...[
            const Divider(height: 1, thickness: 1, color: AppColors.line),
            TextButton(
              key: const ValueKey('ai_card_show_more'),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: AppColors.mainAppColor,
              ),
              onPressed: () => setState(() => _expanded = true),
              child: Text(
                ChatUi.tr('ai_assistant.show_more', {'n': '$hidden'}),
                style: AppTextTheme.captionBold.copyWith(
                  color: AppColors.mainAppColor,
                ),
              ),
            ),
          ],
          if (widget.result.totalCount != null &&
              widget.result.totalCount! > rows.length)
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Text(
                ChatUi.tr('ai_assistant.showing_of', {
                  'n': '${rows.length}',
                  'total': '${widget.result.totalCount}',
                }),
                textAlign: TextAlign.center,
                style: AppTextTheme.labelSmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ListRowTile extends StatelessWidget {
  const _ListRowTile({required this.row, this.rank});

  final ListRow row;
  final int? rank;

  @override
  Widget build(BuildContext context) {
    final (badgeBg, badgeFg) = ChatUi.tone(row.badgeTone);
    return Semantics(
      container: true,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.backgroundColor2,
                borderRadius: BorderRadius.circular(10),
              ),
              child: rank != null
                  ? Text(
                      '$rank',
                      style: AppTextTheme.body2Bold.copyWith(
                        color: AppColors.mainAppColor,
                      ),
                    )
                  : Icon(
                      ChatUi.icon(row.icon),
                      size: 20,
                      color: AppColors.mainAppColor,
                    ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.body2.copyWith(
                      color: AppColors.textDark,
                    ),
                  ),
                  if (row.subtitle != null &&
                      ChatUi.rowText(row.subtitle!).isNotEmpty)
                    Text(
                      ChatUi.rowText(row.subtitle!),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            if (row.value != null) ...[
              SizedBox(width: 8.w),
              ChatUi.ltr(
                row.value!,
                AppTextTheme.captionBold.copyWith(color: AppColors.textDark),
              ),
            ],
            if (row.badge != null) ...[
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  ChatUi.rowText(row.badge!),
                  style: AppTextTheme.captionBold.copyWith(color: badgeFg),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Compact table; horizontally scrollable when wider than the bubble.
class TableCard extends StatelessWidget {
  const TableCard({super.key, required this.result, this.maxRows = 8});

  final TableResult result;
  final int maxRows;

  @override
  Widget build(BuildContext context) => _CardFrame(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CardTitle(result),
        _TableBody(result: result, maxRows: maxRows),
        for (final f in result.footer) ...[
          const Divider(height: 1, thickness: 1, color: AppColors.line),
          _KeyValueRow(item: f),
        ],
      ],
    ),
  );
}

class _TableBody extends StatefulWidget {
  const _TableBody({required this.result, required this.maxRows});

  final TableResult result;
  final int maxRows;

  @override
  State<_TableBody> createState() => _TableBodyState();
}

class _TableBodyState extends State<_TableBody> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final rows = _expanded ? r.rows : r.rows.take(widget.maxRows).toList();
    final head = AppTextTheme.labelSmall.copyWith(
      color: AppColors.textMuted,
      fontWeight: FontWeight.w700,
    );
    final cell = AppTextTheme.caption.copyWith(color: AppColors.textDark);
    Widget c(String s, int i, TextStyle st) => r.numericColumns.contains(i)
        ? ChatUi.ltr(s, st, align: TextAlign.end)
        : Text(s, style: st, maxLines: 2, overflow: TextOverflow.ellipsis);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Table(
            columnWidths: {
              0: const FlexColumnWidth(2.4),
              for (var i = 1; i < r.columnKeys.length; i++)
                i: const FlexColumnWidth(1.2),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.line)),
                ),
                children: [
                  for (var i = 0; i < r.columnKeys.length; i++)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 6.h,
                        horizontal: 2.w,
                      ),
                      child: c(ChatUi.tr(r.columnKeys[i]), i, head),
                    ),
                ],
              ),
              for (final row in rows)
                TableRow(
                  children: [
                    for (var i = 0; i < r.columnKeys.length; i++)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 6.h,
                          horizontal: 2.w,
                        ),
                        child: c(i < row.length ? row[i] : '', i, cell),
                      ),
                  ],
                ),
            ],
          ),
        ),
        if (!_expanded && r.rows.length > widget.maxRows)
          TextButton(
            key: const ValueKey('ai_table_show_more'),
            style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: () => setState(() => _expanded = true),
            child: Text(
              ChatUi.tr('ai_assistant.show_more', {
                'n': '${r.rows.length - widget.maxRows}',
              }),
              style: AppTextTheme.captionBold.copyWith(
                color: AppColors.mainAppColor,
              ),
            ),
          ),
      ],
    );
  }
}

/// Details of one invoice / customer / product (+ optional lines table).
class EntityCard extends StatelessWidget {
  const EntityCard({super.key, required this.result});

  final EntityResult result;

  @override
  Widget build(BuildContext context) => _CardFrame(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(12.w, 12.h, 12.w, 8.h),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor2,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  ChatUi.icon(result.icon),
                  size: 20,
                  color: AppColors.mainAppColor,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ChatUi.tr(result.titleKey, result.titleArgs),
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                    ChatUi.ltr(
                      result.heading,
                      AppTextTheme.body2Bold.copyWith(
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        for (final f in result.fields) ...[
          const Divider(height: 1, thickness: 1, color: AppColors.line),
          _KeyValueRow(item: f),
        ],
        if (result.table != null) ...[
          const Divider(height: 1, thickness: 1, color: AppColors.line),
          _CardTitle(result.table!),
          _TableBody(result: result.table!, maxRows: 6),
          for (final f in result.table!.footer) ...[
            const Divider(height: 1, thickness: 1, color: AppColors.line),
            _KeyValueRow(item: f),
          ],
        ],
      ],
    ),
  );
}

/// "No results" card.
class EmptyCard extends StatelessWidget {
  const EmptyCard({super.key, required this.result});

  final EmptyResult result;

  @override
  Widget build(BuildContext context) => _CardFrame(
    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
    child: Row(
      children: [
        const Icon(Icons.inbox_outlined, color: AppColors.textMuted, size: 22),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            ChatUi.tr(result.messageKey),
            style: AppTextTheme.caption.copyWith(color: AppColors.textMuted),
          ),
        ),
      ],
    ),
  );
}
