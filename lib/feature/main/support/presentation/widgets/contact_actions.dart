import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/services/contact_launcher.dart';
import '../../domain/entities/contact_channel.dart';
import 'package:one_pos/core/widgets/feedback/feedback.dart';

void _snack(
  BuildContext context,
  String message, {
  AppSnackBarType type = AppSnackBarType.error,
}) {
  AppSnackBar.show(context, message, type: type);
}

Future<void> launchChannel(
  BuildContext context,
  ContactChannel channel, {
  String? message,
}) async {
  final ok = await const ContactLauncher().open(channel, message: message);
  if (!ok && context.mounted) {
    _snack(context, 'support.launch_failed'.tr());
  }
}

Future<void> copyChannel(BuildContext context, ContactChannel channel) async {
  await Clipboard.setData(ClipboardData(text: channel.display));
  if (context.mounted) {
    // UI-016: a successful copy is confirmed as success.
    _snack(
      context,
      'support.copied'.tr(args: [channel.display]),
      type: AppSnackBarType.success,
    );
  }
}
