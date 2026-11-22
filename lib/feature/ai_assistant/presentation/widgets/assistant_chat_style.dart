import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../../../../core/constant/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

/// Markdown style for the model text inside assistant bubbles — AppColors +
/// AppTextTheme (app font, responsive `.sp`) only.
class AssistantChatStyle {
  const AssistantChatStyle._();

  /// Markdown inside assistant bubbles (lists, bold, small tables).
  static MarkdownStyleSheet markdown() {
    final p = AppTextTheme.body2.copyWith(
      color: AppColors.textDark,
      height: 1.55,
    );
    final bold = AppTextTheme.body2Bold.copyWith(color: AppColors.textDark);
    return MarkdownStyleSheet(
      p: p,
      strong: bold,
      em: p.copyWith(fontStyle: FontStyle.italic),
      h1: AppTextTheme.titleSmallBold.copyWith(color: AppColors.textDark),
      h2: AppTextTheme.body1Bold.copyWith(color: AppColors.textDark),
      h3: bold,
      listBullet: p,
      a: p.copyWith(color: AppColors.mainAppColor),
      code: AppTextTheme.caption.copyWith(
        color: AppColors.textDark,
        backgroundColor: AppColors.backgroundColor2,
      ),
      codeblockDecoration: BoxDecoration(
        color: AppColors.backgroundColor2,
        borderRadius: BorderRadius.circular(8),
      ),
      blockquote: p.copyWith(color: AppColors.textMuted),
      blockquoteDecoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      tableHead: AppTextTheme.captionBold.copyWith(color: AppColors.textDark),
      tableBody: AppTextTheme.caption.copyWith(color: AppColors.textDark),
      tableBorder: TableBorder.all(color: AppColors.line),
      tableCellsPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      horizontalRuleDecoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
    );
  }
}
