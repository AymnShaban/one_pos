import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../features/support/data/models/contact_channel.dart';

class ContactLauncher {
  const ContactLauncher();

  static String get defaultQuoteMessage => 'support.whatsapp_greeting'.tr();

  Uri uriFor(ContactChannel channel, {String? message}) {
    switch (channel.type) {
      case ContactType.whatsapp:
        final digits = channel.value.replaceAll(RegExp(r'[^0-9]'), '');
        final text = Uri.encodeComponent(message ?? defaultQuoteMessage);
        return Uri.parse('https://wa.me/$digits?text=$text');
      case ContactType.phone:
        return Uri(scheme: 'tel', path: channel.value);
      case ContactType.email:
        return Uri(scheme: 'mailto', path: channel.value);
    }
  }

  Future<bool> open(ContactChannel channel, {String? message}) async {
    try {
      return await launchUrl(
        uriFor(channel, message: message),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}
