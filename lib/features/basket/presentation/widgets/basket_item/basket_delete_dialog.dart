part of '../../../basket_imports.dart';

class BasketDeleteDialog extends StatelessWidget {
  final VoidCallback? onCancel;

  const BasketDeleteDialog({super.key, this.onCancel});

  static Future<bool?> show(BuildContext context, {VoidCallback? onCancel}) {
    return showDialog<bool>(
      context: context,
      builder: (_) => BasketDeleteDialog(onCancel: onCancel),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('confirm_delete'.tr(), style: AppTextTheme.bodySmall),
      content: Text(
        'are_you_sure_you_want_to_delete_this_item'.tr(),
        style: AppTextTheme.captionBold,
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context, false);
            onCancel?.call();
          },
          child: Text('cancel'.tr()),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('delete'.tr()),
        ),
      ],
    );
  }
}
