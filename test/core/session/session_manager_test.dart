import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/permissions/permissions.dart';
import 'package:one_pos/core/session/session_manager.dart';
import 'package:one_pos/feature/auth/models/user_model.dart';

UserModel buildUser({
  bool full = false,
  bool showPrice = false,
  List<String> branches = const [],
}) =>
    UserModel(
      userId: 1,
      userName: 'u',
      fullUserName: 'User',
      token: 't',
      fullAccess: full,
      showPrice: showPrice,
      userBranchesList: branches,
    );

/// Fake of the stored-session clear (stands in for HiveServiceImpl.clearSession).
class _FakeStore {
  int clears = 0;
  UserModel? user;
  _FakeStore(this.user);
  Future<void> clear() async {
    clears++;
    user = null; // token + user wiped
  }
}

void main() {
  group('SessionManager.logout', () {
    late _FakeStore store;
    late PermissionService permissions;
    late int scopedResets;
    late int navCalls;
    late SessionManager sm;

    SessionManager build({UserModel? initialUser}) {
      store = _FakeStore(initialUser);
      permissions = PermissionService(userReader: () => store.user);
      scopedResets = 0;
      navCalls = 0;
      return SessionManager(
        clearStoredSession: store.clear,
        permissions: permissions,
        resetScopedState: () => scopedResets++,
        navigateToLogin: () => navCalls++,
      );
    }

    test('clears the stored session (token + user)', () async {
      sm = build(initialUser: buildUser(showPrice: true));
      expect(permissions.isAuthenticated, isTrue);
      await sm.logout(navigate: false);
      expect(store.clears, 1);
      expect(store.user, isNull);
    });

    test('resets PermissionService to guest', () async {
      sm = build(initialUser: buildUser(full: true, showPrice: true));
      await sm.logout(navigate: false);
      expect(permissions.isAuthenticated, isFalse);
      expect(permissions.canSeePrices, isFalse);
      // Proxy for "logged-out user cannot access protected features".
      expect(permissions.can(AppFeature.pos), PermissionDecision.denied);
    });

    test('resets user-scoped in-memory state', () async {
      sm = build(initialUser: buildUser());
      await sm.logout(navigate: false);
      expect(scopedResets, 1);
    });

    test('is safe to call more than once', () async {
      sm = build(initialUser: buildUser(showPrice: true));
      await sm.logout(navigate: false);
      await sm.logout(navigate: false);
      expect(store.clears, 2); // idempotent, no throw
      expect(permissions.isAuthenticated, isFalse);
    });

    test('de-duplicates navigation across concurrent logouts', () async {
      sm = build(initialUser: buildUser());
      await Future.wait([sm.logout(), sm.logout(), sm.logout()]);
      expect(navCalls, 1); // only one navigation despite 3 logouts
    });

    test('onAuthenticated re-enables navigation for a later logout', () async {
      sm = build(initialUser: buildUser());
      await sm.logout();
      expect(navCalls, 1);
      await sm.logout();
      expect(navCalls, 1); // still guarded
      sm.onAuthenticated(); // simulate a fresh login
      await sm.logout();
      expect(navCalls, 2);
    });

    test('switching users keeps no previous permissions or scoped state',
        () async {
      sm = build(initialUser: buildUser(showPrice: true, branches: ['1']));
      expect(permissions.isBranchAllowed(1), isTrue);
      expect(permissions.canSeePrices, isTrue);

      await sm.logout(navigate: false);
      expect(scopedResets, 1); // scoped data reset on the way out
      expect(permissions.isAuthenticated, isFalse);

      // Simulate login as user B.
      store.user = buildUser(showPrice: false, branches: ['2']);
      permissions.refresh();
      sm.onAuthenticated();

      expect(permissions.canSeePrices, isFalse);
      expect(permissions.isBranchAllowed(2), isTrue);
      expect(permissions.isBranchAllowed(1), isFalse);
    });

    test('still demotes permissions even if storage clear throws', () async {
      store = _FakeStore(buildUser(showPrice: true));
      permissions = PermissionService(userReader: () => store.user);
      final failing = SessionManager(
        clearStoredSession: () async {
          store.user = null; // user is gone…
          throw StateError('disk error'); // …but clear throws
        },
        permissions: permissions,
        navigateToLogin: () {},
      );
      await failing.logout(navigate: false);
      expect(permissions.isAuthenticated, isFalse);
    });
  });

  group('SessionManager.shouldInvalidateOn401', () {
    test('invalidates only when the 401 is for the current token', () {
      expect(
        SessionManager.shouldInvalidateOn401(
          currentToken: 'abc',
          requestAuthHeader: 'Bearer abc',
        ),
        isTrue,
      );
    });

    test('ignores a 401 for a stale/previous token', () {
      expect(
        SessionManager.shouldInvalidateOn401(
          currentToken: 'newToken',
          requestAuthHeader: 'Bearer oldToken',
        ),
        isFalse,
      );
    });

    test('ignores a 401 when there is no current session', () {
      expect(
        SessionManager.shouldInvalidateOn401(
          currentToken: null,
          requestAuthHeader: 'Bearer abc',
        ),
        isFalse,
      );
      expect(
        SessionManager.shouldInvalidateOn401(
          currentToken: '',
          requestAuthHeader: null,
        ),
        isFalse,
      );
    });

    test('ignores a 401 for a tokenless request (e.g. login attempt)', () {
      expect(
        SessionManager.shouldInvalidateOn401(
          currentToken: 'abc',
          requestAuthHeader: null,
        ),
        isFalse,
      );
    });
  });
}
