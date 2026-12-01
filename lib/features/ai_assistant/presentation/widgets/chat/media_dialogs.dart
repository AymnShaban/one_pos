import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../data/models/assistant_media.dart';
import 'chat_ui_support.dart';

Future<bool?> showAttachSheet(BuildContext context, {required bool camera}) =>
    showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => AttachSourceSheet(camera: camera),
    );

Future<void> showImageViewer(BuildContext context, AssistantImage image) =>
    showDialog<void>(
      context: context,
      barrierColor: AppColors.black.withValues(alpha: 0.9),
      builder: (ctx) => AssistantImageViewer(image: image),
    );

class AttachSourceSheet extends StatelessWidget {
  const AttachSourceSheet({super.key, required this.camera});

  final bool camera;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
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
            AttachSourceTile(
              key: const ValueKey('ai_attach_gallery'),
              icon: Icons.photo_library_outlined,
              labelKey: 'ai_assistant.attach_gallery',
              onTap: () => Navigator.pop(context, false),
            ),
            if (camera)
              AttachSourceTile(
                key: const ValueKey('ai_attach_camera'),
                icon: Icons.photo_camera_outlined,
                labelKey: 'ai_assistant.attach_camera',
                onTap: () => Navigator.pop(context, true),
              ),
          ],
        ),
      ),
    );
  }
}

class AttachSourceTile extends StatelessWidget {
  const AttachSourceTile({
    super.key,
    required this.icon,
    required this.labelKey,
    required this.onTap,
  });

  final IconData icon;
  final String labelKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 56,
      leading: Icon(icon, color: AppColors.mainAppColor),
      title: Text(ChatUi.tr(labelKey)),
      onTap: onTap,
    );
  }
}

class AssistantImageViewer extends StatelessWidget {
  const AssistantImageViewer({super.key, required this.image});

  final AssistantImage image;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: InteractiveViewer(
            child: Center(child: Image.memory(image.bytes)),
          ),
        ),
        PositionedDirectional(
          top: MediaQuery.paddingOf(context).top + 8,
          end: 8,
          child: IconButton(
            key: const ValueKey('ai_image_viewer_close'),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded),
            color: AppColors.whiteColor,
          ),
        ),
      ],
    );
  }
}
