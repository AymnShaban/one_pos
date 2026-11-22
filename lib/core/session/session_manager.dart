import '../permissions/permission_service.dart';

/// Phase-02 (D-02) — the single, centralized logout / session-termination
/// operation. Both the user-initiated logout (Settings) and the automatic
/// 401 path funnel through [logout] so the session is always torn down the
/// same way.
///
/// Dependencies are injected as plain callbacks so this class is fully
/// unit-testable without Hive, GetIt, or the Flutter navigator. The service
/// locator wires the real implementations:
/// * [clearStoredSession] → `HiveServiceImpl.clearSession()`
/// * [resetScopedState]   → reset user-scoped in-memory singletons (BasketBloc)
/// * [navigateToLogin]    → `NavigationService` → Login, clearing the stack
class SessionManager {
  final Future<void> Function() _clearStoredSession;
  final PermissionService _permissions;
  final void Function()? _resetScopedState;
  final void Function()? _navigateToLogin;
  final String? Function()? _currentToken;
  final void Function()? _notifySessionExpired;

  /// Guards against duplicate navigation when several 401s (or a 401 racing a
  /// manual logout) arrive close together. Reset by [onAuthenticated] on the
  /// next successful login.
  bool _navigating = false;

  /// The in-progress (or completed) session-expiry teardown. Several 401s that
  /// arrive together all await this one future, so the session is cleared,
  /// the message shown and the navigation done exactly once. Reset by
  /// [onAuthenticated].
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

  /// True once a session-expiry teardown has started and no new login has
  /// happened since.
  bool get isSessionExpired => _expiry != null;

  /// Entry point for an HTTP 401 from the network layer.
  ///
  /// The decision depends only on the status code (already known to be 401
  /// by the caller) and on which token the failing request carried — never on
  /// the response body. A 401 for a tokenless request (login attempt) or for a
  /// previous user's token is ignored. Returns whether the session expired.
  Future<bool> handleUnauthorized({String? requestAuthHeader}) async {
    final invalidate = shouldInvalidateOn401(
      currentToken: _currentToken?.call(),
      requestAuthHeader: requestAuthHeader,
    );
    if (!invalidate && _expiry == null) return false;
    await expireSession();
    return true;
  }

  /// Tear down an expired/invalid session exactly once: clear the stored
  /// session, notify the user (localized message) and navigate to Login.
  /// Concurrent callers share the same teardown.
  Future<void> expireSession() {
    return _expiry ??= () async {
      await logout(navigate: false);
      _notifySessionExpired?.call();
      _goToLogin();
    }();
  }

  /// Terminate the local authenticated session.
  ///
  /// Clearing is idempotent (safe to call repeatedly); only the navigation is
  /// de-duplicated. Pass `navigate: false` to clear without routing (e.g. in
  /// tests or when the caller owns navigation).
  Future<void> logout({bool navigate = true}) async {
    // 1-4 & 6: drop stored token + user + user-scoped cached data.
    try {
      await _clearStoredSession();
      // 7: reset user-scoped in-memory state (e.g. the cart singleton).
      _resetScopedState?.call();
    } catch (_) {
      // Best-effort: even if storage clear fails, still demote permissions and
      // navigate so the user can't keep using a protected screen.
    }
    // 5: rebuild the permission snapshot → guest (the user is gone).
    _permissions.refresh();
    // 8-9: leave for login, clearing the protected navigation stack.
    if (navigate) _goToLogin();
  }

  void _goToLogin() {
    if (_navigating) return;
    _navigating = true;
    _navigateToLogin?.call();
  }

  /// Call after a successful login so a later logout can navigate again, and so
  /// a new session is never considered "already navigating away".
  void onAuthenticated() {
    _navigating = false;
    _expiry = null;
  }

  /// Decides whether a `401` should invalidate the *current* session.
  ///
  /// Only true when the failing request carried the token that is still the
  /// active one. A 401 for a request that used an **older** token (a stale
  /// in-flight request from a previous user, or a login attempt with no token)
  /// must NOT tear down the current session — this prevents a late response
  /// from logging out a freshly logged-in user.
  static bool shouldInvalidateOn401({
    required String? currentToken,
    required String? requestAuthHeader,
  }) {
    if (currentToken == null || currentToken.isEmpty) return false;
    return requestAuthHeader == 'Bearer $currentToken';
  }
}
