import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../data/models/assistant_ui_result.dart';
import 'chat_ui_support.dart';
import 'result_card_parts.dart';

class ActionCard extends StatelessWidget {
  const ActionCard({super.key, required this.result});

  final ActionResult result;

  static (IconData, Color, Color) styleOf(ActionKind kind) => switch (kind) {
    ActionKind.navigation => (
      Icons.open_in_new_rounded,
      AppColors.mainAppColor,
      AppColors.backgroundColor2,
    ),
    ActionKind.print => (Icons.print_rounded, AppColors.teal, AppColors.tealBg),
    ActionKind.session => (
      Icons.verified_user_outlined,
      AppColors.green,
      AppColors.greenBg,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final (icon, fg, bg) = styleOf(result.kind);
    final detail = result.detailKey == null
        ? result.detail
        : ChatUi.tr(result.detailKey!);
    return Container(
      key: ValueKey('ai_action_card_${result.kind.name}'),
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: fg),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ChatUi.tr(result.titleKey, result.titleArgs),
                  style: AppTextTheme.captionBold.copyWith(color: fg),
                ),
                if (detail != null && detail.isNotEmpty)
                  Text(
                    detail,
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.textDark,
                    ),
                  ),
              ],
            ),
          ),
          Icon(Icons.check_circle_rounded, size: 18, color: fg),
        ],
      ),
    );
  }
}

class KnowledgeCard extends StatelessWidget {
  const KnowledgeCard({super.key, required this.result});

  final KnowledgeResult result;

  @override
  Widget build(BuildContext context) {
    final source = result.sources.isEmpty ? null : result.sources.first;
    return ResultCardFrame(
      key: const ValueKey('ai_knowledge_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ResultCardTitle(result: result),
          ...result.facts.map(
            (f) => Padding(
              padding: EdgeInsetsDirectional.fromSTEB(14.w, 2.h, 14.w, 4.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 6.h),
                    child: const Icon(
                      Icons.circle,
                      size: 6,
                      color: AppColors.mainAppColor,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      f,
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.textDark,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (source != null) _SourceBadge(url: source),
        ],
      ),
    );
  }
}

class _SourceBadge extends StatelessWidget {
  const _SourceBadge({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(10.w, 6.h, 10.w, 10.h),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () =>
            launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
          decoration: BoxDecoration(
            color: AppColors.backgroundColor2,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.public_rounded,
                size: 14,
                color: AppColors.mainAppColor,
              ),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  ChatUi.tr('ai_assistant.source_website'),
                  style: AppTextTheme.labelSmall.copyWith(
                    color: AppColors.mainAppColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
