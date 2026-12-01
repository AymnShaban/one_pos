import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/datasources/assistant_media_source.dart';
import '../../data/engine/assistant_session_factory.dart';
import '../manager/assistant_app_actions.dart';
import '../screens/ai_assistant_screen.dart';

class AssistantEntryButton extends StatelessWidget {
  const AssistantEntryButton({
    super.key,
    required this.available,
    required this.factory,
    this.media,
    this.targets,
  });

  final AssistantNavigationTargets? targets;

  final bool available;
  final AssistantSessionFactory Function() factory;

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
            builder: (_) => AiAssistantScreen(
              factory: factory(),
              media: media?.call(),
              targets: targets,
            ),
          ),
        ),
        child: const Icon(Icons.auto_awesome),
      ),
    );
  }
}
