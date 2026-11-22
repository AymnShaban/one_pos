import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/feature/main/settings/settings_imports.dart';
import 'package:one_pos/feature/auth/models/user_model.dart';

UserModel user({
  bool full = false,
  String userName = 'cashier01',
  String fullName = 'Sara Ahmed',
  String branches = '1,2',
}) => UserModel(
  userId: 1,
  userName: userName,
  fullUserName: fullName,
  token: 't',
  fullAccess: full,
  userBranches: branches,
);

void main() {
  group('UserSettingsModel.fromSession (pure, real session only)', () {
    test('maps a full-access user to the admin role key', () {
      final m = UserSettingsModel.fromSession(
        user: user(full: true),
        lastLogin: '2026/11/17 09:00',
        appVersion: '1.0.1',
        buildNumber: '4',
      );
      expect(m.role, 'settings.role_admin');
      expect(m.username, 'cashier01');
      expect(m.fullName, 'Sara Ahmed');
      expect(m.branch, '1,2');
      expect(m.appVersion, '1.0.1');
      expect(m.buildNumber, '4');
      expect(m.lastLogin, '2026/11/17 09:00');
      expect(m.isAuthenticated, isTrue);
    });

    test('maps a non-full-access user to the user role key', () {
      final m = UserSettingsModel.fromSession(
        user: user(full: false),
        lastLogin: '',
        appVersion: '1.0.1',
        buildNumber: '4',
      );
      expect(m.role, 'settings.role_user');
    });

    test('falls back to userName when fullUserName is empty', () {
      final m = UserSettingsModel.fromSession(
        user: user(fullName: ''),
        lastLogin: '',
        appVersion: '',
        buildNumber: '',
      );
      expect(m.fullName, 'cashier01');
    });

    test('null user yields an unauthenticated model with no fake data', () {
      final m = UserSettingsModel.fromSession(
        user: null,
        lastLogin: '',
        appVersion: '1.0.1',
        buildNumber: '4',
      );
      expect(m.isAuthenticated, isFalse);
      expect(m.fullName, '');
      expect(m.username, '');
      expect(m.role, '');
      expect(m.branch, '');
      expect(m.appVersion, '1.0.1'); // real metadata still carried
    });
  });
}
