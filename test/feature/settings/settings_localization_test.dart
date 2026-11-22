import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

/// Every `settings.*` key the redesigned Settings UI renders. Guards against a
/// missing localization key (which would surface the raw key to the user).
const requiredSettingsKeys = <String>[
  'title',
  'subtitle',
  'account',
  'username',
  'role',
  'branch',
  'preferences',
  'language',
  'language_subtitle',
  'application',
  'app_version',
  'support',
  'support_subtitle',
  'version_unavailable',
  'session',
  'reset_activation',
  'reset_activation_subtitle',
  'reset_activation_title',
  'reset_activation_message',
  'reset',
  'reset_success',
  'logout',
  'copyright',
  'role_admin',
  'role_user',
  'load_error',
];

const requiredCommonKeys = <String>[
  'confirm',
  'cancel',
  'retry',
  'error',
  'logout_confirmation',
];

Map<String, dynamic> loadJson(String lang) {
  final file = File('assets/translation/$lang.json');
  return json.decode(file.readAsStringSync()) as Map<String, dynamic>;
}

void main() {
  group('Settings localization completeness', () {
    for (final lang in ['en', 'ar']) {
      test('$lang has all required settings.* keys', () {
        final data = loadJson(lang);
        final settings = data['settings'];
        expect(settings, isA<Map>(), reason: '$lang missing settings object');
        final map = settings as Map;
        for (final key in requiredSettingsKeys) {
          expect(
            map.containsKey(key),
            isTrue,
            reason: 'Missing settings.$key in $lang.json',
          );
          expect(
            (map[key] as String).trim(),
            isNotEmpty,
            reason: 'Empty settings.$key in $lang.json',
          );
        }
      });

      test('$lang has all required common.* keys used by Settings', () {
        final common = loadJson(lang)['common'] as Map;
        for (final key in requiredCommonKeys) {
          expect(
            common.containsKey(key),
            isTrue,
            reason: 'Missing common.$key in $lang.json',
          );
        }
      });
    }

    test('no fabricated "few_minutes_ago" value is rendered by the UI', () {
      // The fake "5 minutes ago" system-info card was removed; its key may
      // linger in the JSON but it must not be referenced by Settings code.
      final tab = File(
        'lib/feature/main/settings/presentation/screens/settings_tab.dart',
      ).readAsStringSync();
      expect(tab.contains('few_minutes_ago'), isFalse);
      expect(tab.contains('SystemInfoCard'), isFalse);
    });
  });
}
