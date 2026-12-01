import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import 'chat_ui_support.dart';

class ComposerIconButton extends StatelessWidget {
  const ComposerIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = AppColors.textMuted,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: ChatUi.tr(tooltip),
    constraints: const BoxConstraints(minWidth: 44, minHeight: 48),
    padding: EdgeInsets.zero,
    onPressed: onTap,
    icon: Icon(icon, size: 24),
    color: color,
    disabledColor: AppColors.line,
  );
}

class ComposerSendButton extends StatelessWidget {
  const ComposerSendButton({
    super.key,
    required this.busy,
    required this.onSend,
    required this.onStop,
  });

  final bool busy;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: ChatUi.tr(busy ? 'ai_assistant.stop' : 'ai_assistant.send'),
    child: Material(
      color: AppColors.mainAppColor,
      shape: const CircleBorder(),
      child: InkWell(
        key: ValueKey(busy ? 'ai_stop_button' : 'ai_send_button'),
        customBorder: const CircleBorder(),
        onTap: busy ? onStop : onSend,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            busy ? Icons.stop_rounded : Icons.send_rounded,
            color: AppColors.whiteColor,
            size: 22,
          ),
        ),
      ),
    ),
  );
}
