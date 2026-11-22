import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constant/app_colors.dart';
import '../../data/assistant_media_source.dart';
import '../../data/assistant_session_factory.dart';
import '../screens/ai_assistant_screen.dart';

/// Floating entry point to the assistant (Home tab only). Returns an empty
/// box — no button at all — when [available] is false (unsupported platform,
/// Firebase not ready, or no authenticated user).
class AssistantEntryButton extends StatelessWidget {
  const AssistantEntryButton({
    super.key,
    required this.available,
    required this.factory,
    this.media,
  });

  final bool available;
  final AssistantSessionFactory Function() factory;

  /// Voice notes + image attachments (null hides those controls).
  final AssistantMediaSource Function()? media;

  @override
  Widget build(BuildContext context) {
    if (!available) return const SizedBox.shrink();
    final label = 'ai_assistant.open'.tr();
    return Semantics(
      button: true,
      label: label,
      child: FloatingActionButton(
        key: const ValueKey('ai_assistant_fab'),
        heroTag: 'ai_assistant_fab',
        tooltip: label,
        backgroundColor: AppColors.mainAppColor,
        foregroundColor: AppColors.whiteColor,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                AiAssistantScreen(factory: factory(), media: media?.call()),
          ),
        ),
        child: const Icon(Icons.auto_awesome),
      ),
    );
  }
}
