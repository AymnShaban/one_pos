import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import 'chat_ui_support.dart';

class TypingDots extends StatefulWidget {
  const TypingDots({super.key});

  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: ChatUi.tr('ai_assistant.thinking'),
    child: AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Row(
        key: const ValueKey('ai_typing_dots'),
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          3,
          (i) => Container(
            width: 8,
            height: 8,
            margin: const EdgeInsetsDirectional.only(end: 5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.mainAppColor.withValues(
                alpha: 0.35 + 0.65 * _pulse((_c.value - i * 0.18) % 1.0),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  static double _pulse(double t) => t < 0.5 ? t * 2 : (1 - t) * 2;
}
