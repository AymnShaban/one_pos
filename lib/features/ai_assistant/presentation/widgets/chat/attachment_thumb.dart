import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../data/models/assistant_media.dart';
import 'chat_ui_support.dart';

class AttachmentThumb extends StatelessWidget {
  const AttachmentThumb({
    super.key,
    required this.image,
    required this.size,
    required this.onRemove,
    required this.removeKey,
  });

  final AssistantImage image;
  final double size;
  final VoidCallback onRemove;
  final Key removeKey;

  @override
  Widget build(BuildContext context) {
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
              width: size,
              height: size,
              fit: BoxFit.cover,
              cacheWidth: (size * 2).round(),
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => Container(
                width: size,
                height: size,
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
