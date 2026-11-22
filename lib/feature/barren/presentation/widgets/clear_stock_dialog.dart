import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/helper/helper.dart';

class ClearStockDialog extends StatelessWidget {
  final VoidCallback onConfirm;

  const ClearStockDialog({super.key, required this.onConfirm});

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onConfirm,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => ClearStockDialog(onConfirm: onConfirm),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('confirm_clear'.tr(), textAlign: TextAlign.right),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('no'.tr()),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            onConfirm();
          },
          child: Text(
            'yes'.tr(),
            style: const TextStyle(color: Colors.red),
          ),
        ),
      ],
    );
  }
}
