part of '../settings_imports.dart';

/// View model for the Settings screen, built from the *real* authenticated
/// session and the package metadata — no hard-coded or fake values.
///
/// `role` holds a localization **key** (`settings.role_admin` /
/// `settings.role_user`) so the mapper stays pure (no `.tr()`); the UI
/// translates it. `branch` is the raw server branch string (e.g. "1,2") — the
/// app has no branch-name lookup here, so it is shown verbatim rather than
/// invented.
class UserSettingsModel extends Equatable {
  final String fullName;
  final String username;
  final String role; // localization key
  final String branch;
  final String lastLogin;
  final String appVersion;
  final String buildNumber;

  const UserSettingsModel({
    this.fullName = '',
    this.username = '',
    this.role = '',
    this.branch = '',
    this.lastLogin = '',
    this.appVersion = '',
    this.buildNumber = '',
  });

  bool get isAuthenticated => username.isNotEmpty || fullName.isNotEmpty;

  UserSettingsModel copyWith({
    String? fullName,
    String? username,
    String? role,
    String? branch,
    String? lastLogin,
    String? appVersion,
    String? buildNumber,
  }) {
    return UserSettingsModel(
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      role: role ?? this.role,
      branch: branch ?? this.branch,
      lastLogin: lastLogin ?? this.lastLogin,
      appVersion: appVersion ?? this.appVersion,
      buildNumber: buildNumber ?? this.buildNumber,
    );
  }

  /// Pure mapper from the cached session + app metadata. No I/O, no `.tr()`,
  /// no fake data — safe to unit-test directly.
  static UserSettingsModel fromSession({
    required UserModel? user,
    required String lastLogin,
    required String appVersion,
    required String buildNumber,
  }) {
    if (user == null) {
      return UserSettingsModel(
        appVersion: appVersion,
        buildNumber: buildNumber,
        lastLogin: lastLogin,
      );
    }
    final name = user.fullUserName.isNotEmpty
        ? user.fullUserName
        : user.userName;
    return UserSettingsModel(
      fullName: name,
      username: user.userName,
      role: user.fullAccess ? 'settings.role_admin' : 'settings.role_user',
      branch: user.userBranches,
      lastLogin: lastLogin,
      appVersion: appVersion,
      buildNumber: buildNumber,
    );
  }

  @override
  List<Object?> get props => [
    fullName,
    username,
    role,
    branch,
    lastLogin,
    appVersion,
    buildNumber,
  ];
}
