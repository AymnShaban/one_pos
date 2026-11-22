import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/services/contact_launcher.dart';
import 'package:one_pos/feature/main/support/domain/entities/contact_channel.dart';

void main() {
  const launcher = ContactLauncher();

  group('ContactLauncher.uriFor', () {
    test('whatsapp strips non-digits and encodes the message', () {
      const channel = ContactChannel(
        id: 'wa',
        type: ContactType.whatsapp,
        label: 'Kuwait',
        value: '+965 6616 6102',
        display: '+965 6616 6102',
      );
      final uri = launcher.uriFor(channel, message: 'hi there');
      expect(uri.scheme, 'https');
      expect(uri.host, 'wa.me');
      expect(uri.path, '/96566166102');
      expect(uri.queryParameters['text'], 'hi there');
    });

    test('phone builds a tel: URI with the raw value', () {
      const channel = ContactChannel(
        id: 'tel',
        type: ContactType.phone,
        label: 'Kuwait',
        value: '+96522281418',
        display: '+965 2228 1418',
      );
      final uri = launcher.uriFor(channel);
      expect(uri.scheme, 'tel');
      expect(uri.path, '+96522281418');
    });

    test('email builds a mailto: URI with the raw value', () {
      const channel = ContactChannel(
        id: 'mail',
        type: ContactType.email,
        label: 'Sales',
        value: 'sales@theonesystemco.com',
        display: 'sales@theonesystemco.com',
      );
      final uri = launcher.uriFor(channel);
      expect(uri.scheme, 'mailto');
      expect(uri.path, 'sales@theonesystemco.com');
    });
  });
}
