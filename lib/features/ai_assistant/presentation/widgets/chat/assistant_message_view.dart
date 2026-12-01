import 'package:flutter/material.dart';
import 'package:flutter_ai_toolkit/flutter_ai_toolkit.dart';

import '../../manager/assistant_chat_messages.dart';
import '../../manager/assistant_llm_provider.dart';
import 'assistant_message_content.dart';
import 'chat_bubbles.dart';
import 'result_cards.dart';
import 'tool_status_chip.dart';
import 'typing_dots.dart';
import 'unverified_numbers_note.dart';

class AssistantMessageView extends StatelessWidget {
  const AssistantMessageView({
    super.key,
    required this.message,
    required this.meta,
    required this.running,
    this.onRetry,
  });

  final ChatMessage message;
  final AssistantMessageMeta meta;
  final bool running;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (message.origin.isUser) {
      return UserBubble(
        text: AssistantChatMessages.visibleText(message),
        time: meta.time,
        images: AssistantChatMessages.imagesOf(message.attachments),
      );
    }
    final children = [
      ...meta.tools.map(
        (t) => Align(
          alignment: AlignmentDirectional.centerStart,
          child: ToolStatusChip(status: t),
        ),
      ),
      ..._content(),
    ];
    return AssistantBubble(
      time: running ? null : meta.time,
      children: children.isEmpty ? const [TypingDots()] : children,
    );
  }

  List<Widget> _content() {
    final text = (message.text ?? '').trim();
    if (meta.failure != null) {
      return [
        AssistantErrorContent(
          message: text,
          onRetry: meta.retryable ? onRetry : null,
        ),
      ];
    }
    final cards = meta.cards;
    final parts = AssistantMessageMeta.splitReply(text, cards.isNotEmpty);
    return [
      if (parts.intro.isNotEmpty) AssistantMarkdown(parts.intro),
      ...cards.map((c) => AssistantResultCard(result: c)),
      if (parts.rest.isNotEmpty) AssistantMarkdown(parts.rest),
      if (meta.unverified && !running) const UnverifiedNumbersNote(),
      if (running) const TypingDots(),
    ];
  }
}
