part of '../../new_invoice_imports.dart';

class _EditDialog extends StatefulWidget {
  final String title;
  final String initialValue;
  final String? suffix;
  final bool isText;
  final ValueChanged<String> onConfirm;

  const _EditDialog({
    required this.title,
    required this.initialValue,
    required this.onConfirm,
    this.suffix,
    this.isText = false,
  });

  @override
  State<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<_EditDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r)),
      title: Text(widget.title,
          style: AppTextTheme.body2Bold.copyWith(color: AppColors.black)),
      content: TextField(
        controller: _controller,
        keyboardType:
        widget.isText ? TextInputType.text : TextInputType.number,
        decoration: InputDecoration(
          suffixText: widget.suffix,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.r),
            borderSide:
            BorderSide(color: AppColors.mainAppColor, width: 2),
          ),
        ),
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.mainAppColor),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r)),
                ),
                child: Text(
                  'common.cancel'.tr(),
                  style: AppTextTheme.caption
                      .copyWith(color: AppColors.mainAppColor),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  widget.onConfirm(_controller.text);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mainAppColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r)),
                  elevation: 0,
                ),
                child: Text(
                  'common.confirm'.tr(),
                  style: AppTextTheme.caption
                      .copyWith(color: AppColors.white),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
