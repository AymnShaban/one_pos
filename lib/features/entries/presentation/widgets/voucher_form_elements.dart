import '../../entries_imports.dart';

class VoucherFieldStyles {
  const VoucherFieldStyles._();

  static BoxDecoration field({Color? borderColor, double? borderWidth}) {
    return BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12.r),
      border: Border.all(
        color: borderColor ?? AppColors.line,
        width: borderWidth ?? 1,
      ),
    );
  }

  static InputDecoration input(String hint) {
    return InputDecoration(
      border: InputBorder.none,
      contentPadding: EdgeInsetsDirectional.symmetric(
        horizontal: 16.w,
        vertical: 8,
      ),
      hintText: hint,
      hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13.sp),
    );
  }

  static String formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

class VoucherFieldLabel extends StatelessWidget {
  const VoucherFieldLabel({
    super.key,
    required this.label,
    this.isRequired = false,
  });

  final String label;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (isRequired)
          Text(
            ' *',
            style: TextStyle(
              fontSize: 13.sp,
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
      ],
    );
  }
}

class VoucherValidationMessage extends StatelessWidget {
  const VoucherValidationMessage({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 4.h),
      child: Text(
        message,
        style: TextStyle(color: Colors.red, fontSize: 12.sp),
      ),
    );
  }
}

class VoucherEmptyHint extends StatelessWidget {
  const VoucherEmptyHint({
    super.key,
    required this.message,
    this.boxed = false,
  });

  final String message;
  final bool boxed;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      message,
      style: const TextStyle(color: AppColors.textMuted),
    );
    if (!boxed) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: text,
      );
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: VoucherFieldStyles.field(),
      child: text,
    );
  }
}

class VoucherLabeledField extends StatelessWidget {
  const VoucherLabeledField({
    super.key,
    required this.label,
    required this.child,
    this.isRequired = false,
    this.validationMessage,
  });

  final String label;
  final bool isRequired;
  final Widget child;
  final String? validationMessage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VoucherFieldLabel(label: label, isRequired: isRequired),
        SizedBox(height: 6.h),
        child,
        if (validationMessage != null)
          VoucherValidationMessage(message: validationMessage!),
      ],
    );
  }
}
