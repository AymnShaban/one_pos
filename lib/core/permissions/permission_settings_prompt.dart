import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

abstract final class PermissionSettingsPrompt {
  static Future<void> show(BuildContext context, {required String messageKey}) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: AlertDialog(
          title: Text('permission.required_title'.tr()),
          content: Text(messageKey.tr()),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('permission.not_now'.tr()),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                openAppSettings();
              },
              child: Text('permission.open_settings'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
