import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class KeyboardAccessoryBar extends StatelessWidget {
  const KeyboardAccessoryBar({
    super.key,
    required this.showNavigation,
    required this.onPrevious,
    required this.onNext,
    required this.onDone,
  });

  static const double height = 44;

  static const Color _background = Color(0xFFF1F2F4);
  static const Color _divider = Color(0xFFD1D3D9);

  final bool showNavigation;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return TextFieldTapRegion(
      child: ExcludeFocus(
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Material(
            color: _background,
            child: Container(
              height: height,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: _divider, width: 0.5)),
              ),
              child: Row(
                children: [
                  if (showNavigation) ...[
                    Semantics(
                      label: 'keyboard.previous'.tr(),
                      child: IconButton(
                        key: const ValueKey('keyboard_accessory_previous'),
                        icon: const Icon(Icons.keyboard_arrow_up_rounded),
                        color: accent,
                        onPressed: onPrevious,
                      ),
                    ),
                    Semantics(
                      label: 'keyboard.next'.tr(),
                      child: IconButton(
                        key: const ValueKey('keyboard_accessory_next'),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded),
                        color: accent,
                        onPressed: onNext,
                      ),
                    ),
                  ],
                  const Spacer(),
                  TextButton(
                    key: const ValueKey('keyboard_accessory_done'),
                    onPressed: onDone,
                    child: Text(
                      'keyboard.done'.tr(),
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
