import 'package:flutter/services.dart';

import '../manager/activation_code_parser.dart';

class ActivationPasteFormatter extends TextInputFormatter {
  const ActivationPasteFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.contains('-')) return newValue;
    if (text.length > kActivationCodeGroupLength) {
      return TextEditingValue(
        text: text.substring(0, kActivationCodeGroupLength),
        selection: const TextSelection.collapsed(
          offset: kActivationCodeGroupLength,
        ),
      );
    }
    return newValue;
  }
}
