import 'package:genkit/genkit.dart';

class GenkitHistory {
  const GenkitHistory._();

  static const int keepMediaTurns = 2;

  static const String mediaPlaceholder =
      '[An image was shared earlier in this conversation; it is no longer '
      'attached. Ask the user to attach it again if you need to see it.]';

  static List<Message> withoutOldMedia(Iterable<Message> messages) {
    final list = messages.toList();
    var kept = 0;
    for (var i = list.length - 1; i >= 0; i--) {
      final m = list[i];
      if (m.role != Role.user || !m.content.any((p) => p.isMedia)) continue;
      if (kept < keepMediaTurns) {
        kept++;
        continue;
      }
      list[i] = Message(
        role: m.role,
        content: [
          for (final p in m.content)
            if (!p.isMedia) p,
          TextPart(text: mediaPlaceholder),
        ],
        metadata: m.metadata,
      );
    }
    return list;
  }

  static List<Message> trimmed(List<Message> history, int maxMessages) {
    if (history.length <= maxMessages) return List.of(history);
    var start = history.length - maxMessages;
    while (start < history.length && history[start].role != Role.user) {
      start++;
    }
    return history.sublist(start);
  }
}
