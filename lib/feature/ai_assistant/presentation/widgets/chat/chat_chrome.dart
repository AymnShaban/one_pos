import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../../../core/widgets/feedback/feedback.dart';
import '../../../data/assistant_media_source.dart';
import '../../../domain/assistant_engine.dart';
import '../../../domain/assistant_media.dart';
import 'chat_ui_support.dart';
import 'composer_media.dart';
import 'message_widgets.dart';

/// White header: back arrow, assistant avatar tile, bold title + green-dot
/// status line, clear-chat action at the end.
class AssistantHeader extends StatelessWidget implements PreferredSizeWidget {
  const AssistantHeader({super.key, required this.onClear});

  /// Null disables the clear action (nothing to clear / busy).
  final VoidCallback? onClear;

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.whiteColor,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 72,
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.line)),
          ),
          padding: EdgeInsetsDirectional.only(start: 4.w, end: 8.w),
          child: Row(
            children: [
              IconButton(
                key: const ValueKey('ai_back'),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.arrow_back_rounded),
                color: AppColors.mainAppColor,
              ),
              const AssistantAvatar(size: 44),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ChatUi.tr('ai_assistant.title'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body1Bold.copyWith(
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Flexible(
                          child: Text(
                            ChatUi.tr('ai_assistant.subtitle_ready'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextTheme.caption.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey('ai_clear_chat'),
                tooltip: ChatUi.tr('ai_assistant.clear_chat'),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: onClear,
                icon: const Icon(Icons.cleaning_services_outlined),
                color: AppColors.textMuted,
                disabledColor: AppColors.line,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One suggestion: localized prompt + icon.
class AssistantSuggestion {
  const AssistantSuggestion({required this.labelKey, required this.icon});
  final String labelKey;
  final IconData icon;
}

/// Horizontally scrollable suggestion pills (white, primary border/text).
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
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (context, i) {
          final s = suggestions[i];
          final label = ChatUi.tr(s.labelKey);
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
                key: ValueKey('ai_suggestion_$i'),
                customBorder: const StadiumBorder(),
                onTap: enabled ? () => onTap(label) : null,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(s.icon, size: 18, color: AppColors.mainAppColor),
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
        },
      ),
    );
  }
}

/// White input bar with a top border: rounded field (fill
/// backgroundColor, radius 26) with the circular send button inside at the
/// end; while busy the button is a stop button. Disclaimer underneath.
///
/// With a [media] source (and a model that accepts media) it also offers:
/// * an attach button (gallery — several at once — or camera) with
///   thumbnails above the field and a remove action on each;
/// * a microphone: tap to record (pulsing dot, duration, level), then stop
///   (✓) to convert the speech to text with the configured AI model, or
///   cancel (✕). The text lands IN THE FIELD for review — never sent
///   automatically.
class AssistantInputBar extends StatefulWidget {
  const AssistantInputBar({
    super.key,
    required this.busy,
    required this.onSend,
    required this.onStop,
    this.maxLength = 800,
    this.media,
    this.mediaPolicy = const AssistantMediaPolicy(),
    this.mediaSupported = false,
    this.onSendWithImages,
    this.onTranscribe,
  });

  final bool busy;
  final ValueChanged<String> onSend;
  final VoidCallback onStop;
  final int maxLength;

  /// Device media (image picker + recorder). Null hides attach / mic.
  final AssistantMediaSource? media;
  final AssistantMediaPolicy mediaPolicy;

  /// The configured model accepts image / audio input. If false the media
  /// controls are hidden (never pretend the model can see or hear).
  final bool mediaSupported;

  /// Sends text + images in one message (text may be empty).
  final void Function(String text, List<AssistantImage> images)?
  onSendWithImages;

  /// Voice note → text.
  final Future<TranscriptionResult> Function(
    Uint8List audio, {
    required String mimeType,
  })?
  onTranscribe;

  @override
  State<AssistantInputBar> createState() => _AssistantInputBarState();
}

enum _Voice { idle, recording, transcribing }

class _AssistantInputBarState extends State<AssistantInputBar> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  final List<AssistantImage> _images = [];
  bool _picking = false;

  _Voice _voice = _Voice.idle;
  VoiceRecorder? _recorder;
  Timer? _ticker;
  Duration _elapsed = Duration.zero;

  bool get _canAttach =>
      widget.media != null &&
      widget.mediaSupported &&
      widget.onSendWithImages != null;
  bool get _canRecord =>
      widget.media != null &&
      widget.mediaSupported &&
      widget.onTranscribe != null;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() => setState(() {});

  @override
  void dispose() {
    _ticker?.cancel();
    final r = _recorder;
    _recorder = null;
    if (r != null) {
      // Leaving the screen while recording: drop the recording.
      r.cancel().whenComplete(r.dispose);
    }
    _controller
      ..removeListener(_onTextChanged)
      ..dispose();
    _focus.dispose();
    super.dispose();
  }

  void _error(String key, [Map<String, String> args = const {}]) {
    if (!mounted) return;
    AppSnackBar.error(context, ChatUi.tr(key, args));
  }

  void _submit() {
    if (widget.busy || _voice != _Voice.idle || _picking) return;
    final t = _controller.text.trim();
    if (_images.isNotEmpty && widget.onSendWithImages != null) {
      widget.onSendWithImages!(t, List.of(_images));
    } else if (t.isNotEmpty) {
      widget.onSend(t);
    } else {
      return;
    }
    _controller.clear();
    setState(_images.clear);
  }

  // ── images ──

  Future<void> _attach() async {
    final media = widget.media!;
    final policy = widget.mediaPolicy;
    final room = policy.maxImagesPerMessage - _images.length;
    if (room <= 0) {
      _error('ai_assistant.image_limit', {
        'n': '${policy.maxImagesPerMessage}',
      });
      return;
    }
    final camera = await showAttachSheet(context, camera: media.canUseCamera);
    if (camera == null || !mounted) return;
    setState(() => _picking = true);
    try {
      final picked = camera
          ? [
              ?await media.pickImage(camera: true, policy: policy),
            ]
          : await media.pickImages(policy: policy, limit: room);
      for (final p in picked) {
        final r = policy.accept(
          p.bytes,
          alreadyAttached: _images.length,
          name: p.name,
        );
        if (r.image != null) {
          _images.add(r.image!);
          continue;
        }
        switch (r.rejection!) {
          case ImageRejection.tooMany:
            _error('ai_assistant.image_limit', {
              'n': '${policy.maxImagesPerMessage}',
            });
          case ImageRejection.tooLarge:
            _error('ai_assistant.image_too_large');
          case ImageRejection.unsupportedType:
            _error('ai_assistant.image_unsupported');
          case ImageRejection.empty:
            _error('ai_assistant.image_failed');
        }
        if (r.rejection == ImageRejection.tooMany) break;
      }
    } on MediaAccessDenied catch (e) {
      _error(
        e.what == 'camera'
            ? 'ai_assistant.camera_permission_denied'
            : 'ai_assistant.photos_permission_denied',
      );
    } catch (_) {
      _error('ai_assistant.image_failed');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  // ── voice ──

  Future<void> _startRecording() async {
    final rec = widget.media!.createRecorder();
    try {
      if (!await rec.requestPermission()) {
        await rec.dispose();
        _error('ai_assistant.voice_permission_denied');
        return;
      }
      await rec.start();
    } catch (_) {
      await rec.dispose();
      _error('ai_assistant.voice_failed');
      return;
    }
    if (!mounted) {
      await rec.cancel();
      await rec.dispose();
      return;
    }
    _focus.unfocus();
    setState(() {
      _recorder = rec;
      _voice = _Voice.recording;
      _elapsed = Duration.zero;
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsed += const Duration(seconds: 1));
      if (_elapsed >= widget.mediaPolicy.maxRecording) _stopRecording();
    });
  }

  Future<void> _cancelRecording() async {
    _ticker?.cancel();
    final rec = _recorder;
    _recorder = null;
    setState(() => _voice = _Voice.idle);
    if (rec != null) {
      await rec.cancel();
      await rec.dispose();
    }
  }

  Future<void> _stopRecording() async {
    _ticker?.cancel();
    final rec = _recorder;
    if (rec == null || _voice != _Voice.recording) return;
    _recorder = null;
    setState(() => _voice = _Voice.transcribing);
    Uint8List? wav;
    try {
      wav = await rec.stop();
    } catch (_) {
      wav = null;
    } finally {
      await rec.dispose();
    }
    if (wav == null) {
      if (mounted) setState(() => _voice = _Voice.idle);
      _error('ai_assistant.voice_empty');
      return;
    }
    final r = await widget.onTranscribe!(wav, mimeType: 'audio/wav');
    if (!mounted) return;
    setState(() => _voice = _Voice.idle);
    final text = r.text?.trim() ?? '';
    if (r.failure != null) {
      _error('ai_assistant.voice_failed');
    } else if (text.isEmpty) {
      _error('ai_assistant.voice_empty');
    } else {
      // Into the field for review / editing — NOT sent.
      final current = _controller.text.trim();
      final next = current.isEmpty ? text : '$current $text';
      final capped = next.length > widget.maxLength
          ? next.substring(0, widget.maxLength)
          : next;
      _controller.value = TextEditingValue(
        text: capped,
        selection: TextSelection.collapsed(offset: capped.length),
      );
      _focus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final recordingUi = _voice != _Voice.idle;
    final hasContent =
        _controller.text.trim().isNotEmpty || _images.isNotEmpty;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.whiteColor,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 10.h, 12.w, 6.h),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AttachmentPreviewStrip(
              images: _images,
              loading: _picking,
              onRemove: (i) => setState(() => _images.removeAt(i)),
            ),
            if (_images.isNotEmpty || _picking) SizedBox(height: 8.h),
            Container(
              constraints: const BoxConstraints(minHeight: 52),
              decoration: BoxDecoration(
                color: AppColors.backgroundColor,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: _voice == _Voice.recording
                      ? AppColors.red
                      : AppColors.line,
                ),
              ),
              padding: EdgeInsetsDirectional.only(
                start: _canAttach && !recordingUi ? 2 : 16,
                end: 4,
              ),
              child: Row(
                children: [
                  if (_canAttach && !recordingUi)
                    _ComposerIcon(
                      key: const ValueKey('ai_attach_button'),
                      icon: Icons.add_photo_alternate_outlined,
                      tooltip: 'ai_assistant.attach_image',
                      onTap: _picking ? null : _attach,
                    ),
                  Expanded(
                    child: recordingUi
                        ? RecordingStrip(
                            elapsed: _elapsed,
                            transcribing: _voice == _Voice.transcribing,
                            level: _recorder?.level,
                          )
                        : TextField(
                            key: const ValueKey('ai_input'),
                            controller: _controller,
                            focusNode: _focus,
                            minLines: 1,
                            maxLines: 4,
                            maxLength: widget.maxLength,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _submit(),
                            style: AppTextTheme.body2.copyWith(
                              color: AppColors.textDark,
                            ),
                            decoration: InputDecoration(
                              isCollapsed: true,
                              counterText: '',
                              border: InputBorder.none,
                              hintText: ChatUi.tr(
                                _images.isEmpty
                                    ? 'ai_assistant.input_hint'
                                    : 'ai_assistant.input_hint_image',
                              ),
                              hintStyle: AppTextTheme.body2.copyWith(
                                color: AppColors.textMuted,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                            ),
                          ),
                  ),
                  SizedBox(width: 4.w),
                  if (_voice == _Voice.recording) ...[
                    _ComposerIcon(
                      key: const ValueKey('ai_voice_cancel'),
                      icon: Icons.close_rounded,
                      tooltip: 'ai_assistant.voice_cancel',
                      onTap: _cancelRecording,
                    ),
                    _ComposerIcon(
                      key: const ValueKey('ai_voice_stop'),
                      icon: Icons.check_circle_rounded,
                      tooltip: 'ai_assistant.voice_stop',
                      color: AppColors.mainAppColor,
                      onTap: _stopRecording,
                    ),
                  ] else if (_canRecord &&
                      _voice == _Voice.idle &&
                      !hasContent &&
                      !widget.busy)
                    _ComposerIcon(
                      key: const ValueKey('ai_mic_button'),
                      icon: Icons.mic_none_rounded,
                      tooltip: 'ai_assistant.voice_record',
                      onTap: _startRecording,
                    ),
                  if (!recordingUi || widget.busy) ...[
                    SizedBox(width: 2.w),
                    _RoundButton(
                      busy: widget.busy,
                      onSend: _submit,
                      onStop: widget.onStop,
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              ChatUi.tr('ai_assistant.disclaimer'),
              textAlign: TextAlign.center,
              style: AppTextTheme.labelSmall.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 48 dp icon button used inside the composer field.
class _ComposerIcon extends StatelessWidget {
  const _ComposerIcon({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = AppColors.textMuted,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: ChatUi.tr(tooltip),
    constraints: const BoxConstraints(minWidth: 44, minHeight: 48),
    padding: EdgeInsets.zero,
    onPressed: onTap,
    icon: Icon(icon, size: 24),
    color: color,
    disabledColor: AppColors.line,
  );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.busy,
    required this.onSend,
    required this.onStop,
  });

  final bool busy;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: ChatUi.tr(busy ? 'ai_assistant.stop' : 'ai_assistant.send'),
    child: Material(
      color: AppColors.mainAppColor,
      shape: const CircleBorder(),
      child: InkWell(
        key: ValueKey(busy ? 'ai_stop_button' : 'ai_send_button'),
        customBorder: const CircleBorder(),
        onTap: busy ? onStop : onSend,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            // Material's send icon mirrors in RTL (matchTextDirection).
            busy ? Icons.stop_rounded : Icons.send_rounded,
            color: AppColors.whiteColor,
            size: 22,
          ),
        ),
      ),
    ),
  );
}
