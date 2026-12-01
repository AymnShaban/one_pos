import 'dart:typed_data';

import '../../../data/datasources/assistant_media_source.dart';
import '../../../data/models/assistant_media.dart';

class ComposerNotice {
  const ComposerNotice(this.key, [this.args = const {}]);

  final String key;
  final Map<String, String> args;
}

class ComposerImageIntake {
  const ComposerImageIntake({
    this.accepted = const [],
    this.notices = const [],
  });

  final List<AssistantImage> accepted;
  final List<ComposerNotice> notices;

  static Future<ComposerImageIntake> pick({
    required AssistantMediaSource media,
    required AssistantMediaPolicy policy,
    required bool camera,
    required int alreadyAttached,
  }) async {
    final room = policy.maxImagesPerMessage - alreadyAttached;
    try {
      final picked = camera
          ? [?await media.pickImage(camera: true, policy: policy)]
          : await media.pickImages(policy: policy, limit: room);
      return _accept(picked, policy, alreadyAttached);
    } on MediaAccessDenied catch (e) {
      return ComposerImageIntake(
        notices: [
          ComposerNotice(
            e.what == 'camera'
                ? 'ai_assistant.camera_permission_denied'
                : 'ai_assistant.photos_permission_denied',
          ),
        ],
      );
    } catch (_) {
      return const ComposerImageIntake(
        notices: [ComposerNotice('ai_assistant.image_failed')],
      );
    }
  }

  static ComposerNotice limitNotice(AssistantMediaPolicy policy) =>
      ComposerNotice('ai_assistant.image_limit', {
        'n': '${policy.maxImagesPerMessage}',
      });

  static ComposerImageIntake _accept(
    List<({Uint8List bytes, String name})> picked,
    AssistantMediaPolicy policy,
    int alreadyAttached,
  ) {
    final accepted = <AssistantImage>[];
    final notices = <ComposerNotice>[];
    for (final p in picked) {
      final r = policy.accept(
        p.bytes,
        alreadyAttached: alreadyAttached + accepted.length,
        name: p.name,
      );
      if (r.image != null) {
        accepted.add(r.image!);
        continue;
      }
      notices.add(switch (r.rejection!) {
        ImageRejection.tooMany => limitNotice(policy),
        ImageRejection.tooLarge => const ComposerNotice(
          'ai_assistant.image_too_large',
        ),
        ImageRejection.unsupportedType => const ComposerNotice(
          'ai_assistant.image_unsupported',
        ),
        ImageRejection.empty => const ComposerNotice(
          'ai_assistant.image_failed',
        ),
      });
      if (r.rejection == ImageRejection.tooMany) break;
    }
    return ComposerImageIntake(accepted: accepted, notices: notices);
  }
}
