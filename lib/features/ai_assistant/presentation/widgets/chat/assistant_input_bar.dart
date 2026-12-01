import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../../../core/widgets/feedback/feedback.dart';
import '../../../data/datasources/assistant_media_source.dart';
import '../../../data/engine/assistant_engine.dart';
import '../../../data/models/assistant_media.dart';
import 'attachment_preview_strip.dart';
import 'chat_ui_support.dart';
import 'composer_field.dart';
import 'composer_image_intake.dart';
import 'composer_voice_controller.dart';
import 'media_dialogs.dart';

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

  final AssistantMediaSource? media;
  final AssistantMediaPolicy mediaPolicy;

  final bool mediaSupported;

  final void Function(String text, List<AssistantImage> images)?
  onSendWithImages;

  final Future<TranscriptionResult> Function(
    Uint8List audio, {
    required String mimeType,
  })?
  onTranscribe;

  @override
  State<AssistantInputBar> createState() => _AssistantInputBarState();
}

class _AssistantInputBarState extends State<AssistantInputBar> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  final List<AssistantImage> _images = [];
  bool _picking = false;

  final _voice = ComposerVoiceController();

  bool get _mediaReady => widget.media != null && widget.mediaSupported;
  bool get _canAttach => _mediaReady && widget.onSendWithImages != null;
  bool get _canRecord => _mediaReady && widget.onTranscribe != null;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_refresh);
    _voice.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _voice
      ..removeListener(_refresh)
      ..dispose();
    _controller
      ..removeListener(_refresh)
      ..dispose();
    _focus.dispose();
    super.dispose();
  }

  void _notify(ComposerNotice notice) {
    if (!mounted) return;
    AppSnackBar.error(context, ChatUi.tr(notice.key, notice.args));
  }

  void _submit() {
    if (widget.busy || !_voice.isIdle || _picking) return;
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

  Future<void> _attach() async {
    final media = widget.media!;
    final policy = widget.mediaPolicy;
    if (policy.maxImagesPerMessage - _images.length <= 0) {
      _notify(ComposerImageIntake.limitNotice(policy));
      return;
    }
    final camera = await showAttachSheet(context, camera: media.canUseCamera);
    if (camera == null || !mounted) return;
    setState(() => _picking = true);
    final intake = await ComposerImageIntake.pick(
      media: media,
      policy: policy,
      camera: camera,
      alreadyAttached: _images.length,
    );
    if (!mounted) return;
    _images.addAll(intake.accepted);
    intake.notices.forEach(_notify);
    setState(() => _picking = false);
  }

  Future<void> _startRecording() async {
    final notice = await _voice.start(
      widget.media!,
      maxRecording: widget.mediaPolicy.maxRecording,
      onLimitReached: _stopRecording,
    );
    if (notice != null) return _notify(notice);
    if (mounted && _voice.voice == ComposerVoice.recording) _focus.unfocus();
  }

  Future<void> _stopRecording() async {
    if (_voice.voice != ComposerVoice.recording) return;
    final wav = await _voice.stop();
    if (wav == null) {
      if (mounted) _voice.finish();
      _notify(const ComposerNotice('ai_assistant.voice_empty'));
      return;
    }
    final r = await widget.onTranscribe!(wav, mimeType: 'audio/wav');
    if (!mounted) return;
    _voice.finish();
    final text = r.text?.trim() ?? '';
    if (r.failure != null) {
      _notify(const ComposerNotice('ai_assistant.voice_failed'));
    } else if (text.isEmpty) {
      _notify(const ComposerNotice('ai_assistant.voice_empty'));
    } else {
      _appendTranscript(text);
    }
  }

  void _appendTranscript(String text) {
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

  @override
  Widget build(BuildContext context) {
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
            ComposerField(
              controller: _controller,
              focusNode: _focus,
              maxLength: widget.maxLength,
              voice: _voice.voice,
              busy: widget.busy,
              canAttach: _canAttach,
              canRecord: _canRecord,
              picking: _picking,
              hasImages: _images.isNotEmpty,
              elapsed: _voice.elapsed,
              level: _voice.level,
              onAttach: _attach,
              onSubmit: _submit,
              onStop: widget.onStop,
              onStartRecording: _startRecording,
              onCancelRecording: _voice.cancel,
              onStopRecording: _stopRecording,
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
