part of '../../settings_imports.dart';

class UserSettingsModel extends Equatable {
  final String fullName;
  final String username;
  final String role;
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
