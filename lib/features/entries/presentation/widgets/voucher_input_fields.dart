import 'package:easy_localization/easy_localization.dart';

import '../../../../core/keyboard/keyboard_focus.dart';
import '../../entries_imports.dart';
import 'voucher_form_elements.dart';

class VoucherTextInputField extends StatefulWidget {
  const VoucherTextInputField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.isRequired = false,
    this.isNumeric = false,
    this.maxLines = 1,
    this.height,
    this.hasError = false,
    this.errorMessage,
    this.onChanged,
    this.textInputAction,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final bool isRequired;
  final bool isNumeric;
  final int maxLines;
  final double? height;
  final bool hasError;
  final String? errorMessage;
  final ValueChanged<String>? onChanged;

  final TextInputAction? textInputAction;

  @override
  State<VoucherTextInputField> createState() => _VoucherTextInputFieldState();
}

class _VoucherTextInputFieldState extends State<VoucherTextInputField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: widget.controller,
      focusNode: _focusNode,
      maxLines: widget.maxLines,
      keyboardType: widget.isNumeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : null,
      textInputAction: widget.textInputAction,
      scrollPadding: const EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + kFloatingActionButtonMargin * 2 + 56,
      ),
      onEditingComplete: widget.textInputAction == TextInputAction.next
          ? KeyboardFocus.nextOrDone
          : null,
      style: TextStyle(fontSize: 14.sp, color: AppColors.textDark),
      decoration: VoucherFieldStyles.input(widget.hint),
      onChanged: widget.onChanged,
    );
    return VoucherLabeledField(
      label: widget.label,
      isRequired: widget.isRequired,
      validationMessage: widget.hasError ? widget.errorMessage : null,
      child: TextFieldTapRegion(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _focusNode.requestFocus,
          child: Container(
            height: widget.height,
            decoration: VoucherFieldStyles.field(
              borderColor: widget.hasError ? Colors.red : null,
              borderWidth: widget.hasError ? 2 : null,
            ),
            child: widget.height != null ? Center(child: field) : field,
          ),
        ),
      ),
    );
  }
}

class VoucherDatePickerField extends StatelessWidget {
  const VoucherDatePickerField({
    super.key,
    required this.label,
    required this.date,
    required this.onPicked,
    this.placeholder,
    this.isRequired = false,
  });

  final String label;
  final DateTime? date;
  final String? placeholder;
  final bool isRequired;
  final ValueChanged<DateTime> onPicked;

  Future<void> _pick(BuildContext context) async {
    final picked = await AppDatePicker.show(
      context: context,
      initialDate: date ?? DateTime.now(),
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final current = date;
    return VoucherLabeledField(
      label: label,
      isRequired: isRequired,
      child: InkWell(
        onTap: () => _pick(context),
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          decoration: VoucherFieldStyles.field(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                current != null
                    ? VoucherFieldStyles.formatDate(current)
                    : (placeholder ?? ''),
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: current != null
                      ? AppColors.textDark
                      : AppColors.textMuted,
                ),
              ),
              Icon(Icons.calendar_today, size: 20.sp, color: AppColors.brand),
            ],
          ),
        ),
      ),
    );
  }
}

class VoucherCheckFields extends StatelessWidget {
  const VoucherCheckFields({
    super.key,
    required this.checkNumberController,
    required this.dueDate,
    required this.onDueDatePicked,
  });

  final TextEditingController checkNumberController;
  final DateTime? dueDate;
  final ValueChanged<DateTime> onDueDatePicked;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        VoucherTextInputField(
          label: 'check_number'.tr(),
          controller: checkNumberController,
          hint: 'enter_check_number'.tr(),
          textInputAction: TextInputAction.next,
        ),
        SizedBox(height: 12.h),
        VoucherDatePickerField(
          label: 'check_due_date'.tr(),
          date: dueDate,
          placeholder: 'select_due_date'.tr(),
          onPicked: onDueDatePicked,
        ),
      ],
    );
  }
}
