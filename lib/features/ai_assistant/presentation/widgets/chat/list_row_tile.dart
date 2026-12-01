import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../data/models/assistant_ui_result.dart';
import 'chat_ui_support.dart';

class ResultListRowTile extends StatelessWidget {
  const ResultListRowTile({super.key, required this.row, this.rank});

  final ListRow row;
  final int? rank;

  @override
  Widget build(BuildContext context) {
    final subtitle = row.subtitle == null ? '' : ChatUi.rowText(row.subtitle!);
    return Semantics(
      container: true,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        child: Row(
          children: [
            ResultLeadingBadge(rank: rank, icon: row.icon),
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
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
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
              ResultToneBadge(
                text: ChatUi.rowText(row.badge!),
                tone: row.badgeTone,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ResultLeadingBadge extends StatelessWidget {
  const ResultLeadingBadge({super.key, required this.rank, required this.icon});

  final int? rank;
  final ResultIcon icon;

  @override
  Widget build(BuildContext context) {
    return Container(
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
          : Icon(ChatUi.icon(icon), size: 20, color: AppColors.mainAppColor),
    );
  }
}

class ResultToneBadge extends StatelessWidget {
  const ResultToneBadge({super.key, required this.text, required this.tone});

  final String text;
  final ResultTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = ChatUi.tone(tone);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: AppTextTheme.captionBold.copyWith(color: fg)),
    );
  }
}
