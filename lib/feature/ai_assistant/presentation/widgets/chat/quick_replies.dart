import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/helper/app_date_picker.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../domain/clarification.dart';
import 'chat_ui_support.dart';

/// Quick-reply chips under the assistant's question: enum options, lookup
/// candidates (label + a small detail), or period chips (Today / Yesterday /
/// This week / This month / Custom → the app's date picker). Tapping a chip
/// sends its label as the user's answer; typing a free answer always works.
/// The bar is only shown for the last, unanswered question, so it disappears
/// as soon as anything is sent.
class QuickReplyBar extends StatelessWidget {
  const QuickReplyBar({
    super.key,
    required this.question,
    required this.onSend,
    this.enabled = true,
    this.clock,
  });

  final AssistantQuestion question;
  final ValueChanged<String> onSend;
  final bool enabled;

  /// Injected "today" for the custom range picker (tests).
  final DateTime Function()? clock;

  static const periodKeys = [
    'ai_assistant.qr_today',
    'ai_assistant.qr_yesterday',
    'ai_assistant.qr_this_week',
    'ai_assistant.qr_this_month',
  ];

  List<_Chip> _chips() => [
    if (question.kind == QuestionKind.period) ...[
      for (final k in periodKeys) _Chip(label: ChatUi.tr(k), id: k.split('.').last),
      _Chip(
        label: ChatUi.tr('ai_assistant.qr_custom'),
        id: 'qr_custom',
        icon: Icons.date_range_outlined,
        custom: true,
      ),
    ] else if (question.kind == QuestionKind.choice)
      for (final c in question.choices)
        _Chip(
          label: c.labelKey != null ? ChatUi.tr(c.labelKey!) : c.label!,
          detail: c.detail,
        ),
    if (question.offerCancel)
      _Chip(
        label: ChatUi.tr('ai_assistant.qr_cancel'),
        id: 'qr_cancel',
        icon: Icons.close_rounded,
        muted: true,
      ),
  ];

  Future<void> _pickRange(BuildContext context) async {
    final now = (clock ?? DateTime.now)();
    final today = DateTime(now.year, now.month, now.day);
    final from = await AppDatePicker.show(
      context: context,
      initialDate: DateTime(today.year, today.month, 1),
      lastDate: today,
    );
    if (from == null || !context.mounted) return;
    final to = await AppDatePicker.show(
      context: context,
      initialDate: today,
      firstDate: from,
      lastDate: today,
    );
    if (to == null) return;
    String ymd(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    onSend(
      ChatUi.tr('ai_assistant.qr_custom_value', {
        'from': ymd(from),
        'to': ymd(to),
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chips = _chips();
    if (chips.isEmpty) return const SizedBox.shrink();
    return Padding(
      // Aligned with the bubble (avatar 32 + gap).
      padding: EdgeInsetsDirectional.only(start: 38.w, bottom: 12.h),
      child: Wrap(
        key: const ValueKey('ai_quick_replies'),
        spacing: 8.w,
        runSpacing: 8.h,
        children: [
          for (var i = 0; i < chips.length; i++)
            _QuickReplyChip(
              key: ValueKey('ai_quick_reply_${chips[i].id ?? i}'),
              chip: chips[i],
              enabled: enabled,
              onTap: () => chips[i].custom
                  ? _pickRange(context)
                  : onSend(chips[i].label),
            ),
        ],
      ),
    );
  }
}

class _Chip {
  const _Chip({
    required this.label,
    this.detail,
    this.id,
    this.icon,
    this.custom = false,
    this.muted = false,
  });

  final String label;
  final String? detail;
  final String? id;
  final IconData? icon;
  final bool custom;
  final bool muted;
}

class _QuickReplyChip extends StatelessWidget {
  const _QuickReplyChip({
    super.key,
    required this.chip,
    required this.enabled,
    required this.onTap,
  });

  final _Chip chip;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = !enabled
        ? AppColors.textMuted
        : chip.muted
        ? AppColors.textMuted
        : AppColors.mainAppColor;
    final border = enabled && !chip.muted
        ? AppColors.mainAppColor
        : AppColors.line;
    return Semantics(
      button: true,
      enabled: enabled,
      label: chip.detail == null ? chip.label : '${chip.label}, ${chip.detail}',
      excludeSemantics: true,
      child: ConstrainedBox(
        // Never wider than the chat column (long names wrap / ellipsize).
        constraints: BoxConstraints(maxWidth: 300.w),
        child: Material(
          color: AppColors.whiteColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: border),
          ),
          child: InkWell(
            customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            onTap: enabled ? onTap : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (chip.icon != null) ...[
                      Icon(chip.icon, size: 16, color: fg),
                      SizedBox(width: 6.w),
                    ],
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            chip.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextTheme.caption.copyWith(
                              color: fg,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (chip.detail != null && chip.detail!.isNotEmpty)
                            Text(
                              chip.detail!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.ltr,
                              style: AppTextTheme.caption.copyWith(
                                color: AppColors.textMuted,
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
