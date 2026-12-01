import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../data/models/assistant_ui_result.dart';
import 'chat_ui_support.dart';

class ToolStatusChip extends StatelessWidget {
  const ToolStatusChip({super.key, required this.status});

  final ToolStatus status;

  bool get _busy =>
      status.state == ToolRunState.running ||
      status.state == ToolRunState.needsInput;

  String get _key {
    final base = 'ai_assistant.tool.${status.toolName}';
    return switch (status.state) {
      ToolRunState.running || ToolRunState.needsInput => '$base.running',
      ToolRunState.done => '$base.done',
      ToolRunState.failed => 'ai_assistant.tool_failed',
      ToolRunState.awaitingConfirmation => 'ai_assistant.awaiting_confirmation',
      ToolRunState.cancelled => 'ai_assistant.action_cancelled',
    };
  }

  (Color, Color, IconData) get _style => switch (status.state) {
    ToolRunState.running || ToolRunState.needsInput => (
      AppColors.backgroundColor2,
      AppColors.mainAppColor,
      Icons.sync,
    ),
    ToolRunState.done => (
      AppColors.greenBg,
      AppColors.green,
      Icons.check_circle_outline,
    ),
    ToolRunState.failed => (
      AppColors.redBg,
      AppColors.red,
      Icons.error_outline,
    ),
    ToolRunState.awaitingConfirmation => (
      AppColors.amberBg,
      AppColors.amber,
      Icons.shield_outlined,
    ),
    ToolRunState.cancelled => (
      AppColors.lightGray,
      AppColors.textMuted,
      Icons.block_rounded,
    ),
  };

  String get _label {
    var label = ChatUi.tr(_key);
    if (label == _key.split('.').last ||
        label.toLowerCase() == 'running' ||
        label.toLowerCase() == 'done') {
      label = ChatUi.tr(
        status.state == ToolRunState.running
            ? 'ai_assistant.checking_data'
            : 'ai_assistant.tool_done_generic',
      );
    }
    return label;
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = _style;
    final label = _label;
    return Semantics(
      liveRegion: _busy || status.state == ToolRunState.awaitingConfirmation,
      label: label,
      child: Container(
        key: ValueKey('ai_tool_chip_${status.toolName}_${status.state.name}'),
        padding: EdgeInsetsDirectional.fromSTEB(10.w, 6.h, 12.w, 6.h),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: fg.withValues(alpha: 0.18)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _busy
                ? SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  )
                : Icon(icon, size: 16, color: fg),
            SizedBox(width: 6.w),
            Flexible(
              child: Text(
                label,
                style: AppTextTheme.caption.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
