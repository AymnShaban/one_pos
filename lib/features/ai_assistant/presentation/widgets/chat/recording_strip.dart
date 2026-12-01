import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import 'chat_ui_support.dart';

class RecordingStrip extends StatefulWidget {
  const RecordingStrip({
    super.key,
    required this.elapsed,
    required this.transcribing,
    this.level,
  });

  final Duration elapsed;
  final bool transcribing;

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

  late final Animation<double> _opacity = Tween(
    begin: 0.35,
    end: 1.0,
  ).animate(_pulse);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.transcribing) return const TranscribingIndicator();
    return Semantics(
      liveRegion: true,
      label: ChatUi.tr('ai_assistant.voice_recording'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          key: const ValueKey('ai_recording'),
          children: [
            FadeTransition(
              opacity: _opacity,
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
            Expanded(child: RecordingLevelBar(level: widget.level)),
          ],
        ),
      ),
    );
  }
}

class RecordingLevelBar extends StatelessWidget {
  const RecordingLevelBar({super.key, required this.level});

  final Stream<double>? level;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<double>(
      stream: level,
      builder: (context, snap) => ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: level == null ? null : (snap.data ?? 0.05).clamp(0.05, 1.0),
          minHeight: 4,
          backgroundColor: AppColors.line,
          color: AppColors.red,
        ),
      ),
    );
  }
}

class TranscribingIndicator extends StatelessWidget {
  const TranscribingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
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
}
