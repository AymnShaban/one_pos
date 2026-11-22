import '../../feature/auth/models/user_model.dart';

/// An immutable, parsed snapshot of the current user's *verified* permission
/// signals, derived safely from [UserModel]. This is the only place login
/// fields are interpreted, so parsing bugs can't scatter across the app.
///
/// Verified signals (meaning is unambiguous in the login contract):
/// * [isFullAccess]      ← `full_Access`
/// * [showPriceFlag]     ← `showPrice`
/// * [allowedBranchIds]  ← `userBranchesList` ∪ `userBranches` (CSV)
/// * [allowedStoreIds]   ← `userStoresList` ∪ `userStores` (CSV)
/// * [employeeId]        ← `employeeID`
///
/// NOT interpreted here (opaque — see QA_PHASE_01_RBAC.md BLOCKER-1):
/// `accessPermission`, `accBR`, `ciAccP`.
class UserPermissions {
  /// Whether a user is actually resolved (logged in). A guest snapshot has
  /// this false and denies authenticated features.
  final bool isAuthenticated;
  final bool isFullAccess;
  final bool showPriceFlag;
  final Set<int> allowedBranchIds;
  final Set<int> allowedStoreIds;
  final int? employeeId;

  /// Kept only so a future ERP contract can decode it without another login.
  /// Never interpreted today.
  final String rawAccessPermission;

  const UserPermissions({
    required this.isAuthenticated,
    required this.isFullAccess,
    required this.showPriceFlag,
    required this.allowedBranchIds,
    required this.allowedStoreIds,
    required this.employeeId,
    required this.rawAccessPermission,
  });

  /// No authenticated user.
  const UserPermissions.guest()
    : isAuthenticated = false,
      isFullAccess = false,
      showPriceFlag = false,
      allowedBranchIds = const {},
      allowedStoreIds = const {},
      employeeId = null,
      rawAccessPermission = '';

  /// Price visibility: full-access users always see prices; otherwise the
  /// ERP `showPrice` flag decides.
  bool get canSeePrices => isFullAccess || showPriceFlag;

  /// Branch scope. An **empty** allow-list means "no explicit scope was sent"
  /// → treated as unrestricted so existing authorized users don't regress.
  /// (Whether empty should instead mean "no branches" is a backend question —
  /// see QA_PHASE_01_RBAC.md, LIMITATION-2.)
  bool isBranchAllowed(int branchId) =>
      isFullAccess ||
      allowedBranchIds.isEmpty ||
      allowedBranchIds.contains(branchId);

  bool isStoreAllowed(int storeId) =>
      isFullAccess ||
      allowedStoreIds.isEmpty ||
      allowedStoreIds.contains(storeId);

  /// Builds a snapshot from a cached [UserModel]. Null / malformed data is
  /// absorbed into a safe guest-ish snapshot rather than throwing.
  factory UserPermissions.fromUser(UserModel? user) {
    if (user == null) return const UserPermissions.guest();
    return UserPermissions(
      isAuthenticated: true,
      isFullAccess: user.fullAccess,
      showPriceFlag: user.showPrice,
      allowedBranchIds: _parseIds(user.userBranchesList, user.userBranches),
      allowedStoreIds: _parseIds(user.userStoresList, user.userStores),
      employeeId: user.employeeId,
      rawAccessPermission: user.accessPermission,
    );
  }

  /// Merges a typed id list and a CSV string into a clean `Set<int>`,
  /// discarding blanks and non-numeric tokens without throwing.
  static Set<int> _parseIds(List<String>? list, String? csv) {
    final out = <int>{};
    void add(String? raw) {
      if (raw == null) return;
      final v = int.tryParse(raw.trim());
      if (v != null) out.add(v);
    }

    if (list != null) {
      for (final e in list) {
        add(e);
      }
    }
    if (csv != null && csv.trim().isNotEmpty) {
      for (final part in csv.split(RegExp(r'[,;\s]+'))) {
        add(part);
      }
    }
    return out;
  }

  @override
  String toString() =>
      'UserPermissions(auth:$isAuthenticated full:$isFullAccess prices:$canSeePrices '
      'branches:$allowedBranchIds stores:$allowedStoreIds emp:$employeeId)';
}
