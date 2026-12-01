import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../data/models/assistant_ui_result.dart';
import 'chat_ui_support.dart';

class ResultCardFrame extends StatelessWidget {
  const ResultCardFrame({super.key, required this.child, this.padding});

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

class ResultCardTitle extends StatelessWidget {
  const ResultCardTitle({super.key, required this.result, this.subtitle});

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

class ResultDivider extends StatelessWidget {
  const ResultDivider({super.key});

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, thickness: 1, color: AppColors.line);
}

class ResultStatRows extends StatelessWidget {
  const ResultStatRows({super.key, required this.items});

  final List<StatItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: items
          .expand(
            (item) => [const ResultDivider(), ResultKeyValueRow(item: item)],
          )
          .toList(),
    );
  }
}

class ResultKeyValueRow extends StatelessWidget {
  const ResultKeyValueRow({super.key, required this.item});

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

class ResultShowMoreButton extends StatelessWidget {
  const ResultShowMoreButton({
    super.key,
    required this.hidden,
    required this.onPressed,
    this.foregroundColor,
  });

  final int hidden;
  final VoidCallback onPressed;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
      foregroundColor: foregroundColor,
    ),
    onPressed: onPressed,
    child: Text(
      ChatUi.tr('ai_assistant.show_more', {'n': '$hidden'}),
      style: AppTextTheme.captionBold.copyWith(color: AppColors.mainAppColor),
    ),
  );
}
