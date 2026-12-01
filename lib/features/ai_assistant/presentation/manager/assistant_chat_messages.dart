import 'package:flutter_ai_toolkit/flutter_ai_toolkit.dart';

import '../../data/models/assistant_media.dart';

class AssistantChatMessages {
  const AssistantChatMessages._();

  static const String imageOnlyText = '​';

  static String visibleText(ChatMessage m) {
    final t = m.text ?? '';
    return t == imageOnlyText ? '' : t;
  }

  static List<AssistantImage> imagesOf(Iterable<Attachment> attachments) => [
    for (final a in attachments)
      if (a is ImageFileAttachment)
        AssistantImage(bytes: a.bytes, mimeType: a.mimeType, name: a.name),
  ];

  static ChatMessage user(String text, List<AssistantImage> images) =>
      ChatMessage.user(text.isEmpty ? imageOnlyText : text, [
        for (final img in images)
          ImageFileAttachment(
            name: img.name,
            mimeType: img.mimeType,
            bytes: img.bytes,
          ),
      ]);
}
