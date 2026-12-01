import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import 'chat_ui_support.dart';

class AssistantSuggestion {
  const AssistantSuggestion({required this.labelKey, required this.icon});
  final String labelKey;
  final IconData icon;
}

class SuggestionChips extends StatelessWidget {
  const SuggestionChips({
    super.key,
    required this.suggestions,
    required this.onTap,
    this.enabled = true,
  });

  final List<AssistantSuggestion> suggestions;
  final ValueChanged<String> onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 56,
      child: ListView.separated(
        key: const ValueKey('ai_suggestions'),
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4),
        itemCount: suggestions.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (context, i) => SuggestionChip(
          tapKey: ValueKey('ai_suggestion_$i'),
          suggestion: suggestions[i],
          enabled: enabled,
          onTap: onTap,
        ),
      ),
    );
  }
}

class SuggestionChip extends StatelessWidget {
  const SuggestionChip({
    super.key,
    required this.tapKey,
    required this.suggestion,
    required this.enabled,
    required this.onTap,
  });

  final Key tapKey;
  final AssistantSuggestion suggestion;
  final bool enabled;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final label = ChatUi.tr(suggestion.labelKey);
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: AppColors.whiteColor,
        shape: StadiumBorder(
          side: BorderSide(
            color: enabled ? AppColors.mainAppColor : AppColors.line,
          ),
        ),
        child: InkWell(
          key: tapKey,
          customBorder: const StadiumBorder(),
          onTap: enabled ? () => onTap(label) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    suggestion.icon,
                    size: 18,
                    color: AppColors.mainAppColor,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    label,
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.mainAppColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
