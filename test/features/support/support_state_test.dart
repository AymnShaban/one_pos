import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/support/data/models/contact_channel.dart';
import 'package:one_pos/features/support/presentation/manager/support_state.dart';

void main() {
  const channels = [
    ContactChannel(
      id: 'wa',
      type: ContactType.whatsapp,
      label: 'Kuwait',
      value: '+96500000000',
      display: '+965 0000 0000',
    ),
    ContactChannel(
      id: 'tel1',
      type: ContactType.phone,
      label: 'Kuwait',
      value: '+96511111111',
      display: '+965 1111 1111',
    ),
    ContactChannel(
      id: 'tel2',
      type: ContactType.phone,
      label: 'Egypt',
      value: '+20222222222',
      display: '+20 22 222 2222',
    ),
    ContactChannel(
      id: 'mail',
      type: ContactType.email,
      label: 'Sales',
      value: 'sales@example.com',
      display: 'sales@example.com',
    ),
  ];

  group('SupportState.byType', () {
    const state = SupportState(
      status: SupportStatus.loaded,
      channels: channels,
    );

    test('groups phones', () {
      expect(state.byType(ContactType.phone).map((e) => e.id), [
        'tel1',
        'tel2',
      ]);
    });

    test('groups whatsapp', () {
      expect(state.byType(ContactType.whatsapp).map((e) => e.id), ['wa']);
    });

    test('groups email', () {
      expect(state.byType(ContactType.email).map((e) => e.id), ['mail']);
    });

    test('returns empty list for a missing type on empty state', () {
      const empty = SupportState();
      expect(empty.byType(ContactType.phone), isEmpty);
    });
  });
}
