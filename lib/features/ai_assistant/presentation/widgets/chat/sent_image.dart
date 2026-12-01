import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../data/models/assistant_media.dart';
import 'chat_ui_support.dart';
import 'media_dialogs.dart';

class SentImage extends StatelessWidget {
  const SentImage({super.key, required this.image, required this.size});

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
