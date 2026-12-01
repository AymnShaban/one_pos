import 'package:flutter/services.dart';
import '../../../../../core/utils/helper.dart';
import '../../../../../core/responsive/capped_screen_size.dart';

class EditableSmallBox extends StatefulWidget {
  final String value;
  final Function(String) onChanged;

  final int decimals;

  const EditableSmallBox({
    super.key,
    required this.value,
    required this.onChanged,
    this.decimals = 2,
  });

  @override
  State<EditableSmallBox> createState() => _EditableSmallBoxState();
}

class _EditableSmallBoxState extends State<EditableSmallBox> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant EditableSmallBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focusNode.hasFocus && widget.value != _controller.text) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30.ch,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4.cr),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        style: AppTextTheme.captionBold,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textAlign: TextAlign.center,
        inputFormatters: [_DecimalTextInputFormatter(widget.decimals)],
        decoration: const InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: widget.onChanged,
      ),
    );
  }
}

class _DecimalTextInputFormatter extends TextInputFormatter {
  final int decimalRange;

  _DecimalTextInputFormatter(this.decimalRange);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;
    final regExp = RegExp('^\\d*\\.?\\d{0,$decimalRange}\$');
    return regExp.hasMatch(newValue.text) ? newValue : oldValue;
  }
}
