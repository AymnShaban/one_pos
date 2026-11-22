import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../domain/assistant_media.dart';
import 'chat_ui_support.dart';

/// Thumbnails of the images attached to the message being written, each
/// with a remove button; a spinner tile while an image is being loaded.
class AttachmentPreviewStrip extends StatelessWidget {
  const AttachmentPreviewStrip({
    super.key,
    required this.images,
    required this.onRemove,
    this.loading = false,
  });

  final List<AssistantImage> images;
  final ValueChanged<int> onRemove;
  final bool loading;

  static const double size = 64;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty && !loading) return const SizedBox.shrink();
    return SizedBox(
      height: size + 8,
      child: ListView(
        key: const ValueKey('ai_attachments'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(top: 8),
        children: [
          for (var i = 0; i < images.length; i++)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: _Thumb(
                key: ValueKey('ai_attachment_$i'),
                image: images[i],
                onRemove: () => onRemove(i),
                removeKey: ValueKey('ai_attachment_remove_$i'),
              ),
            ),
          if (loading)
            Container(
              key: const ValueKey('ai_attachment_loading'),
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.backgroundColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.line),
              ),
              child: const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.mainAppColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    super.key,
    required this.image,
    required this.onRemove,
    required this.removeKey,
  });

  final AssistantImage image;
  final VoidCallback onRemove;
  final Key removeKey;

  @override
  Widget build(BuildContext context) {
    const s = AttachmentPreviewStrip.size;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Semantics(
          image: true,
          label: ChatUi.tr('ai_assistant.image_preview'),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(
              image.bytes,
              width: s,
              height: s,
              fit: BoxFit.cover,
              cacheWidth: (s * 2).round(), // decode small, not full size
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => Container(
                width: s,
                height: s,
                color: AppColors.lightGray,
                child: const Icon(
                  Icons.broken_image_outlined,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
        ),
        PositionedDirectional(
          top: -6,
          end: -6,
          child: Semantics(
            button: true,
            label: ChatUi.tr('ai_assistant.image_remove'),
            child: Material(
              color: AppColors.textDark,
              shape: const CircleBorder(
                side: BorderSide(color: AppColors.whiteColor, width: 2),
              ),
              child: InkWell(
                key: removeKey,
                customBorder: const CircleBorder(),
                onTap: onRemove,
                child: const Padding(
                  padding: EdgeInsets.all(3),
                  child: Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: AppColors.whiteColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Shown in place of the text field while recording / transcribing: a
/// pulsing red dot, the duration (mm:ss) and a live level bar; or a spinner
/// with "converting speech to text…".
class RecordingStrip extends StatefulWidget {
  const RecordingStrip({
    super.key,
    required this.elapsed,
    required this.transcribing,
    this.level,
  });

  final Duration elapsed;
  final bool transcribing;

  /// 0..1 microphone level (null = no live level).
  final Stream<double>? level;

  static String format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  State<RecordingStrip> createState() => _RecordingStripState();
}

class _RecordingStripState extends State<RecordingStrip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.transcribing) {
      return Semantics(
        liveRegion: true,
        child: Row(
          key: const ValueKey('ai_transcribing'),
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.mainAppColor,
              ),
            ),
            SizedBox(width: 10.w),
            Flexible(
              child: Text(
                ChatUi.tr('ai_assistant.voice_transcribing'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.body2.copyWith(color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      );
    }
    return Semantics(
      liveRegion: true,
      label: ChatUi.tr('ai_assistant.voice_recording'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          key: const ValueKey('ai_recording'),
          children: [
            FadeTransition(
              opacity: Tween(begin: 0.35, end: 1.0).animate(_pulse),
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.red,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            ChatUi.ltr(
              RecordingStrip.format(widget.elapsed),
              AppTextTheme.body2Bold.copyWith(color: AppColors.textDark),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: StreamBuilder<double>(
                stream: widget.level,
                builder: (context, snap) => ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: widget.level == null
                        ? null
                        : (snap.data ?? 0.05).clamp(0.05, 1.0),
                    minHeight: 4,
                    backgroundColor: AppColors.line,
                    color: AppColors.red,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet: choose from the gallery or take a photo.
Future<bool?> showAttachSheet(BuildContext context, {required bool camera}) =>
    showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(8.w, 0, 8.w, 12.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: Text(
                  ChatUi.tr('ai_assistant.attach_title'),
                  style: AppTextTheme.body1Bold.copyWith(
                    color: AppColors.textDark,
                  ),
                ),
              ),
              ListTile(
                key: const ValueKey('ai_attach_gallery'),
                minTileHeight: 56,
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.mainAppColor,
                ),
                title: Text(ChatUi.tr('ai_assistant.attach_gallery')),
                onTap: () => Navigator.pop(ctx, false),
              ),
              if (camera)
                ListTile(
                  key: const ValueKey('ai_attach_camera'),
                  minTileHeight: 56,
                  leading: const Icon(
                    Icons.photo_camera_outlined,
                    color: AppColors.mainAppColor,
                  ),
                  title: Text(ChatUi.tr('ai_assistant.attach_camera')),
                  onTap: () => Navigator.pop(ctx, true),
                ),
            ],
          ),
        ),
      ),
    );

/// Full-screen view of an image sent in the chat (pinch to zoom).
Future<void> showImageViewer(BuildContext context, AssistantImage image) =>
    showDialog<void>(
      context: context,
      barrierColor: AppColors.black.withValues(alpha: 0.9),
      builder: (ctx) => Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              child: Center(child: Image.memory(image.bytes)),
            ),
          ),
          PositionedDirectional(
            top: MediaQuery.paddingOf(ctx).top + 8,
            end: 8,
            child: IconButton(
              key: const ValueKey('ai_image_viewer_close'),
              tooltip: MaterialLocalizations.of(ctx).closeButtonTooltip,
              onPressed: () => Navigator.pop(ctx),
              icon: const Icon(Icons.close_rounded),
              color: AppColors.whiteColor,
            ),
          ),
        ],
      ),
    );
