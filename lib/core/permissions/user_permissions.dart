import '../../features/auth/data/models/user_model.dart';

class UserPermissions {
  final bool isAuthenticated;
  final bool isFullAccess;
  final bool showPriceFlag;
  final Set<int> allowedBranchIds;
  final Set<int> allowedStoreIds;
  final int? employeeId;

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

  const UserPermissions.guest()
    : isAuthenticated = false,
      isFullAccess = false,
      showPriceFlag = false,
      allowedBranchIds = const {},
      allowedStoreIds = const {},
      employeeId = null,
      rawAccessPermission = '';

  bool get canSeePrices => isFullAccess || showPriceFlag;

  bool isBranchAllowed(int branchId) =>
      isFullAccess ||
      allowedBranchIds.isEmpty ||
      allowedBranchIds.contains(branchId);

  bool isStoreAllowed(int storeId) =>
      isFullAccess ||
      allowedStoreIds.isEmpty ||
      allowedStoreIds.contains(storeId);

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
