import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import 'chat_ui_support.dart';
import 'composer_buttons.dart';
import 'recording_strip.dart';

enum ComposerVoice { idle, recording, transcribing }

class ComposerField extends StatelessWidget {
  const ComposerField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.maxLength,
    required this.voice,
    required this.busy,
    required this.canAttach,
    required this.canRecord,
    required this.picking,
    required this.hasImages,
    required this.elapsed,
    required this.level,
    required this.onAttach,
    required this.onSubmit,
    required this.onStop,
    required this.onStartRecording,
    required this.onCancelRecording,
    required this.onStopRecording,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final int maxLength;
  final ComposerVoice voice;
  final bool busy;
  final bool canAttach;
  final bool canRecord;
  final bool picking;
  final bool hasImages;
  final Duration elapsed;
  final Stream<double>? level;
  final VoidCallback onAttach;
  final VoidCallback onSubmit;
  final VoidCallback onStop;
  final VoidCallback onStartRecording;
  final VoidCallback onCancelRecording;
  final VoidCallback onStopRecording;

  @override
  Widget build(BuildContext context) {
    final recordingUi = voice != ComposerVoice.idle;
    final hasContent = controller.text.trim().isNotEmpty || hasImages;
    return TextFieldTapRegion(
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: voice == ComposerVoice.recording
                ? AppColors.red
                : AppColors.line,
          ),
        ),
        padding: EdgeInsetsDirectional.only(
          start: canAttach && !recordingUi ? 2 : 16,
          end: 4,
        ),
        child: Row(
          children: [
            if (canAttach && !recordingUi)
              ComposerIconButton(
                key: const ValueKey('ai_attach_button'),
                icon: Icons.add_photo_alternate_outlined,
                tooltip: 'ai_assistant.attach_image',
                onTap: picking ? null : onAttach,
              ),
            Expanded(
              child: recordingUi
                  ? RecordingStrip(
                      elapsed: elapsed,
                      transcribing: voice == ComposerVoice.transcribing,
                      level: level,
                    )
                  : _buildTextField(),
            ),
            SizedBox(width: 4.w),
            if (voice == ComposerVoice.recording) ...[
              ComposerIconButton(
                key: const ValueKey('ai_voice_cancel'),
                icon: Icons.close_rounded,
                tooltip: 'ai_assistant.voice_cancel',
                onTap: onCancelRecording,
              ),
              ComposerIconButton(
                key: const ValueKey('ai_voice_stop'),
                icon: Icons.check_circle_rounded,
                tooltip: 'ai_assistant.voice_stop',
                color: AppColors.mainAppColor,
                onTap: onStopRecording,
              ),
            ] else if (canRecord &&
                voice == ComposerVoice.idle &&
                !hasContent &&
                !busy)
              ComposerIconButton(
                key: const ValueKey('ai_mic_button'),
                icon: Icons.mic_none_rounded,
                tooltip: 'ai_assistant.voice_record',
                onTap: onStartRecording,
              ),
            if (!recordingUi || busy) ...[
              SizedBox(width: 2.w),
              ComposerSendButton(busy: busy, onSend: onSubmit, onStop: onStop),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTextField() {
    return TextField(
      key: const ValueKey('ai_input'),
      controller: controller,
      focusNode: focusNode,
      minLines: 1,
      maxLines: 4,
      maxLength: maxLength,
      textInputAction: TextInputAction.send,
      onSubmitted: (_) => onSubmit(),
      style: AppTextTheme.body2.copyWith(color: AppColors.textDark),
      decoration: InputDecoration(
        isCollapsed: true,
        counterText: '',
        border: InputBorder.none,
        hintText: ChatUi.tr(
          hasImages
              ? 'ai_assistant.input_hint_image'
              : 'ai_assistant.input_hint',
        ),
        hintStyle: AppTextTheme.body2.copyWith(color: AppColors.textMuted),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
      ),
    );
  }
}
