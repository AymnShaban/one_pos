import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../domain/assistant_media.dart';
import '../../../domain/assistant_ui_result.dart';
import '../assistant_chat_style.dart';
import 'chat_ui_support.dart';
import 'composer_media.dart';

const double _bubbleRadius = 16;
const double _tailRadius = 4;

/// Small sparkles avatar next to assistant messages.
class AssistantAvatar extends StatelessWidget {
  const AssistantAvatar({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: AppColors.backgroundColor2,
      borderRadius: BorderRadius.circular(size / 3.2),
    ),
    child: Icon(
      Icons.auto_awesome,
      size: size * 0.55,
      color: AppColors.mainAppColor,
    ),
  );
}

/// What a tool call is doing: running (primary tint + spinner), done
/// (success tint + check), failed (red tint).
class ToolStatusChip extends StatelessWidget {
  const ToolStatusChip({super.key, required this.status});

  final ToolStatus status;

  String get _key {
    final base = 'ai_assistant.tool.${status.toolName}';
    return switch (status.state) {
      ToolRunState.running || ToolRunState.needsInput => '$base.running',
      ToolRunState.done => '$base.done',
      ToolRunState.failed => 'ai_assistant.tool_failed',
    };
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status.state) {
      ToolRunState.running || ToolRunState.needsInput => (
        AppColors.backgroundColor2,
        AppColors.mainAppColor,
      ),
      ToolRunState.done => (AppColors.greenBg, AppColors.green),
      ToolRunState.failed => (AppColors.redBg, AppColors.red),
    };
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
    return Semantics(
      liveRegion: status.state == ToolRunState.running,
      label: label,
      child: Container(
        key: ValueKey('ai_tool_chip_${status.toolName}_${status.state.name}'),
        padding: EdgeInsetsDirectional.fromSTEB(12.w, 7.h, 14.w, 7.h),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            switch (status.state) {
              ToolRunState.running || ToolRunState.needsInput => SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2, color: fg),
              ),
              ToolRunState.done => Icon(
                Icons.check_circle_outline,
                size: 16,
                color: fg,
              ),
              ToolRunState.failed => Icon(
                Icons.error_outline,
                size: 16,
                color: fg,
              ),
            },
            SizedBox(width: 6.w),
            Flexible(
              child: Text(
                label,
                style: AppTextTheme.caption.copyWith(color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three subtle pulsing dots in the primary color.
class TypingDots extends StatefulWidget {
  const TypingDots({super.key});

  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: ChatUi.tr('ai_assistant.thinking'),
    child: AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Row(
        key: const ValueKey('ai_typing_dots'),
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsetsDirectional.only(end: 5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.mainAppColor.withValues(
                  alpha: 0.35 + 0.65 * _pulse((_c.value - i * 0.18) % 1.0),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  static double _pulse(double t) => t < 0.5 ? t * 2 : (1 - t) * 2;
}

/// Assistant message: avatar on the start side, white bordered bubble with
/// the corner next to the avatar reduced, timestamp below.
class AssistantBubble extends StatelessWidget {
  const AssistantBubble({
    super.key,
    required this.children,
    required this.time,
  });

  final List<Widget> children;
  final DateTime? time;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Container(
                  constraints: BoxConstraints(maxWidth: 560.w),
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    border: Border.all(color: AppColors.line),
                    borderRadius: const BorderRadiusDirectional.only(
                      topStart: Radius.circular(_bubbleRadius),
                      topEnd: Radius.circular(_bubbleRadius),
                      bottomStart: Radius.circular(_tailRadius),
                      bottomEnd: Radius.circular(_bubbleRadius),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _spaced(children),
                  ),
                ),
              ),
              SizedBox(width: 6.w),
              const AssistantAvatar(),
            ].reversed.toList(),
          ),
          if (time != null) _Timestamp(time!, startPadding: 44),
        ],
      ),
    );
  }

  static List<Widget> _spaced(List<Widget> c) => [
    for (var i = 0; i < c.length; i++) ...[
      if (i > 0) const SizedBox(height: 10),
      c[i],
    ],
  ];
}

/// User message: primary bubble on the end side, end-bottom corner reduced.
class UserBubble extends StatelessWidget {
  const UserBubble({
    super.key,
    required this.text,
    required this.time,
    this.images = const [],
  });

  final String text;
  final DateTime? time;

  /// Images sent with the message (shown above the text; tap to enlarge).
  final List<AssistantImage> images;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          constraints: BoxConstraints(maxWidth: 520.w),
          margin: EdgeInsetsDirectional.only(start: 48.w),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 11.h),
          decoration: const BoxDecoration(
            color: AppColors.mainAppColor,
            borderRadius: BorderRadiusDirectional.only(
              topStart: Radius.circular(_bubbleRadius),
              topEnd: Radius.circular(_bubbleRadius),
              bottomStart: Radius.circular(_bubbleRadius),
              bottomEnd: Radius.circular(_tailRadius),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (images.isNotEmpty)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var i = 0; i < images.length; i++)
                      _SentImage(
                        key: ValueKey('ai_user_image_$i'),
                        image: images[i],
                        size: images.length == 1 ? 180 : 96,
                      ),
                  ],
                ),
              if (images.isNotEmpty && text.isNotEmpty) SizedBox(height: 8.h),
              if (text.isNotEmpty)
                Text(
                  text,
                  style: AppTextTheme.body2.copyWith(
                    color: AppColors.whiteColor,
                    height: 1.5,
                  ),
                ),
            ],
          ),
        ),
        if (time != null) _Timestamp(time!),
      ],
    ),
  );
}

class _SentImage extends StatelessWidget {
  const _SentImage({super.key, required this.image, required this.size});

  final AssistantImage image;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    button: true,
    label: ChatUi.tr('ai_assistant.image_preview'),
    child: GestureDetector(
      onTap: () => showImageViewer(context, image),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.memory(
          image.bytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
          cacheWidth: (size * 2).round(),
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => SizedBox(
            width: size,
            height: size,
            child: const Icon(
              Icons.broken_image_outlined,
              color: AppColors.whiteColor,
            ),
          ),
        ),
      ),
    ),
  );
}

class _Timestamp extends StatelessWidget {
  const _Timestamp(this.time, {this.startPadding = 0});

  final DateTime time;
  final double startPadding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(top: 4, start: startPadding, end: 4),
    child: ChatUi.ltr(
      ChatUi.time(time),
      AppTextTheme.labelSmall.copyWith(color: AppColors.textMuted),
    ),
  );
}

/// Model text (Markdown) inside an assistant bubble. Malformed Markdown is
/// rendered by flutter_markdown_plus as plain text — it never throws.
class AssistantMarkdown extends StatelessWidget {
  const AssistantMarkdown(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => MarkdownBody(
    data: text,
    styleSheet: AssistantChatStyle.markdown(),
    softLineBreak: true,
  );
}

/// Friendly failure inside the assistant bubble with a Retry button.
class AssistantErrorContent extends StatelessWidget {
  const AssistantErrorContent({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('ai_error_banner'),
    padding: EdgeInsetsDirectional.fromSTEB(12.w, 8.h, 6.w, 8.h),
    decoration: BoxDecoration(
      color: AppColors.redBg,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        const Icon(Icons.error_outline, color: AppColors.red, size: 20),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            message,
            style: AppTextTheme.caption.copyWith(color: AppColors.red),
          ),
        ),
        if (onRetry != null)
          TextButton.icon(
            key: const ValueKey('ai_retry'),
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              foregroundColor: AppColors.red,
            ),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(
              ChatUi.tr('ai_assistant.retry'),
              style: AppTextTheme.captionBold.copyWith(color: AppColors.red),
            ),
          ),
      ],
    ),
  );
}
