import '../../feature/auth/models/user_model.dart';
import 'app_permissions.dart';
import 'user_permissions.dart';

/// Centralized, single source of truth for the current user's permissions.
///
/// Registered as a lazy singleton in the service locator. It reads the cached
/// [UserModel] through an injected [userReader] (defaults to the Hive user
/// cache in production, a closure in tests) and keeps a parsed
/// [UserPermissions] snapshot. Call [refresh] whenever the authenticated user
/// changes (login, logout, reset-activation, 401 redirect) so no stale
/// permissions leak across users.
///
/// Design notes:
/// * Verified rules (prices, branch/store scope, authentication) are enforced.
/// * Everything that would need the opaque ERP `accessPermission` contract
///   returns [PermissionDecision.unknownContract] — a documented, safe-default
///   extension point, NOT a guess. See QA_PHASE_01_RBAC.md (BLOCKER-1).
class PermissionService {
  final UserModel? Function() _userReader;
  UserPermissions _current;

  PermissionService({required UserModel? Function() userReader})
    : _userReader = userReader,
      _current = const UserPermissions.guest() {
    refresh();
  }

  /// Re-reads the cached user and rebuilds the snapshot. Safe against a
  /// throwing reader (falls back to a guest snapshot).
  void refresh() {
    try {
      _current = UserPermissions.fromUser(_userReader());
    } catch (_) {
      _current = const UserPermissions.guest();
    }
  }

  /// The current parsed snapshot.
  UserPermissions get current => _current;

  // ── Verified convenience getters ─────────────────────────────────────────

  bool get isAuthenticated => _current.isAuthenticated;
  bool get isFullAccess => _current.isFullAccess;
  bool get canSeePrices => _current.canSeePrices;
  Set<int> get allowedBranchIds => _current.allowedBranchIds;
  Set<int> get allowedStoreIds => _current.allowedStoreIds;
  int? get employeeId => _current.employeeId;

  bool isBranchAllowed(int branchId) => _current.isBranchAllowed(branchId);
  bool isStoreAllowed(int storeId) => _current.isStoreAllowed(storeId);

  /// Restricts an arbitrary list of branch ids to those the user may use.
  /// With no explicit scope (empty allow-list) or full access, returns the
  /// input unchanged. Use at branch-selection chokepoints for defense in depth
  /// (the server already scopes the branch list, but the client must not offer
  /// an unauthorized id either).
  List<int> filterBranchIds(Iterable<int> ids) =>
      ids.where(isBranchAllowed).toList();

  // ── Core decision API ────────────────────────────────────────────────────

  /// Resolves access for a [feature]/[action]. Pass [branchId]/[storeId] for
  /// scope-sensitive features.
  PermissionDecision can(
    AppFeature feature, {
    AppAction action = AppAction.view,
    int? branchId,
    int? storeId,
  }) {
    // Not logged in → nothing authenticated is permitted.
    if (!_current.isAuthenticated) return PermissionDecision.denied;

    // Full access short-circuits every verified rule.
    if (_current.isFullAccess) return PermissionDecision.allowed;

    switch (feature) {
      case AppFeature.prices:
        return _current.canSeePrices
            ? PermissionDecision.allowed
            : PermissionDecision.denied;

      case AppFeature.branchSelection:
        if (branchId == null) return PermissionDecision.unknownContract;
        return _current.isBranchAllowed(branchId)
            ? PermissionDecision.allowed
            : PermissionDecision.denied;

      case AppFeature.storeSelection:
        if (storeId == null) return PermissionDecision.unknownContract;
        return _current.isStoreAllowed(storeId)
            ? PermissionDecision.allowed
            : PermissionDecision.denied;

      // Everything else needs the opaque ERP permission contract to decide.
      // Safe default (unknownContract ⇒ caller allows) keeps authorized users
      // working; tracked as BLOCKER-1.
      case AppFeature.pos:
      case AppFeature.salesInvoice:
      case AppFeature.discount:
      case AppFeature.customerAccounts:
      case AppFeature.supplierAccounts:
      case AppFeature.accountingEntries:
      case AppFeature.invoiceCollection:
      case AppFeature.stockTaking:
      case AppFeature.reports:
      case AppFeature.settings:
        return PermissionDecision.unknownContract;
    }
  }

  /// Convenience: should the operation proceed? (`allowed` or
  /// `unknownContract` → true; only a verified `denied` → false.)
  bool allows(
    AppFeature feature, {
    AppAction action = AppAction.view,
    int? branchId,
    int? storeId,
  }) => can(
    feature,
    action: action,
    branchId: branchId,
    storeId: storeId,
  ).permits;

  /// Convenience: is this a verified, role-based denial?
  bool isDenied(
    AppFeature feature, {
    AppAction action = AppAction.view,
    int? branchId,
    int? storeId,
  }) => can(
    feature,
    action: action,
    branchId: branchId,
    storeId: storeId,
  ).isBlocked;
}
