import '../permissions/permission_service.dart';

class SessionManager {
  final Future<void> Function() _clearStoredSession;
  final PermissionService _permissions;
  final void Function()? _resetScopedState;
  final void Function()? _navigateToLogin;
  final String? Function()? _currentToken;
  final void Function()? _notifySessionExpired;

  bool _navigating = false;

  Future<void>? _expiry;

  SessionManager({
    required Future<void> Function() clearStoredSession,
    required PermissionService permissions,
    void Function()? resetScopedState,
    void Function()? navigateToLogin,
    String? Function()? currentToken,
    void Function()? notifySessionExpired,
  }) : _clearStoredSession = clearStoredSession,
       _permissions = permissions,
       _resetScopedState = resetScopedState,
       _navigateToLogin = navigateToLogin,
       _currentToken = currentToken,
       _notifySessionExpired = notifySessionExpired;

  bool get isNavigatingToLogin => _navigating;

  bool get isSessionExpired => _expiry != null;

  Future<bool> handleUnauthorized({String? requestAuthHeader}) async {
    final invalidate = shouldInvalidateOn401(
      currentToken: _currentToken?.call(),
      requestAuthHeader: requestAuthHeader,
    );
    if (!invalidate && _expiry == null) return false;
    await expireSession();
    return true;
  }

  Future<void> expireSession() {
    return _expiry ??= () async {
      await logout(navigate: false);
      _notifySessionExpired?.call();
      _goToLogin();
    }();
  }

  Future<void> logout({bool navigate = true}) async {
    try {
      await _clearStoredSession();
      _resetScopedState?.call();
    } catch (_) {}
    _permissions.refresh();
    if (navigate) _goToLogin();
  }

  void _goToLogin() {
    if (_navigating) return;
    _navigating = true;
    _navigateToLogin?.call();
  }

  void onAuthenticated() {
    _navigating = false;
    _expiry = null;
  }

  static bool shouldInvalidateOn401({
    required String? currentToken,
    required String? requestAuthHeader,
  }) {
    if (currentToken == null || currentToken.isEmpty) return false;
    return requestAuthHeader == 'Bearer $currentToken';
  }
}
