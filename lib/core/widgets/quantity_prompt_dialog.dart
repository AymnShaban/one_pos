import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../theme/app_text_theme.dart';
import '../utils/quantity.dart';

class QuantityPromptDialog extends StatefulWidget {
  const QuantityPromptDialog({
    super.key,
    required this.title,
    this.initialText = '',
    this.backgroundColor,
  });

  final String title;
  final String initialText;
  final Color? backgroundColor;

  static Future<int?> show(
    BuildContext context, {
    required String title,
    String initialText = '',
    Color? backgroundColor,
  }) async {
    final raw = await showDialog<String>(
      context: context,
      builder: (_) => QuantityPromptDialog(
        title: title,
        initialText: initialText,
        backgroundColor: backgroundColor,
      ),
    );
    return raw == null ? null : parseWhole(raw);
  }

  static int? parseWhole(String raw) {
    final q = Quantity.parse(raw);
    if (q == null || q < 0 || !Quantity.isWhole(q)) return null;
    return Quantity.round(q).toInt();
  }

  @override
  State<QuantityPromptDialog> createState() => _QuantityPromptDialogState();
}

class _QuantityPromptDialogState extends State<QuantityPromptDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: widget.backgroundColor ?? AppColors.backgroundColor,
      title: Text(widget.title, style: AppTextTheme.bodySmall),
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          hintText: 'Total number of items'.tr(),
          hintStyle: AppTextTheme.captionBold,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'.tr()),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text('Set'.tr()),
        ),
      ],
    );
  }
}
