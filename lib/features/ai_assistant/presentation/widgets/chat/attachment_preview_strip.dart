import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../data/models/assistant_media.dart';
import 'attachment_thumb.dart';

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
      child: ListView.builder(
        key: const ValueKey('ai_attachments'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(top: 8),
        itemCount: images.length + (loading ? 1 : 0),
        itemBuilder: (context, i) {
          if (i >= images.length) return const AttachmentLoadingTile();
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: AttachmentThumb(
              key: ValueKey('ai_attachment_$i'),
              image: images[i],
              size: size,
              onRemove: () => onRemove(i),
              removeKey: ValueKey('ai_attachment_remove_$i'),
            ),
          );
        },
      ),
    );
  }
}

class AttachmentLoadingTile extends StatelessWidget {
  const AttachmentLoadingTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('ai_attachment_loading'),
      width: AttachmentPreviewStrip.size,
      height: AttachmentPreviewStrip.size,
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
    );
  }
}
