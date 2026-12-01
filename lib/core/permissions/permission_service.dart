import '../../features/auth/data/models/user_model.dart';
import 'app_permissions.dart';
import 'user_permissions.dart';

class PermissionService {
  final UserModel? Function() _userReader;
  UserPermissions _current;

  PermissionService({required UserModel? Function() userReader})
    : _userReader = userReader,
      _current = const UserPermissions.guest() {
    refresh();
  }

  void refresh() {
    try {
      _current = UserPermissions.fromUser(_userReader());
    } catch (_) {
      _current = const UserPermissions.guest();
    }
  }

  UserPermissions get current => _current;

  bool get isAuthenticated => _current.isAuthenticated;
  bool get isFullAccess => _current.isFullAccess;
  bool get canSeePrices => _current.canSeePrices;
  Set<int> get allowedBranchIds => _current.allowedBranchIds;
  Set<int> get allowedStoreIds => _current.allowedStoreIds;
  int? get employeeId => _current.employeeId;

  bool isBranchAllowed(int branchId) => _current.isBranchAllowed(branchId);
  bool isStoreAllowed(int storeId) => _current.isStoreAllowed(storeId);

  List<int> filterBranchIds(Iterable<int> ids) =>
      ids.where(isBranchAllowed).toList();

  PermissionDecision can(
    AppFeature feature, {
    AppAction action = AppAction.view,
    int? branchId,
    int? storeId,
  }) {
    if (!_current.isAuthenticated) return PermissionDecision.denied;

    if (_current.isFullAccess) return PermissionDecision.allowed;

    switch (feature) {
      case AppFeature.prices:
        if (_isModification(action)) return PermissionDecision.denied;
        return _current.canSeePrices
            ? PermissionDecision.allowed
            : PermissionDecision.denied;

      case AppFeature.discount:
        if (_isModification(action)) return PermissionDecision.denied;
        return PermissionDecision.unknownContract;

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

      case AppFeature.pos:
      case AppFeature.salesInvoice:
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

  static bool _isModification(AppAction action) => action != AppAction.view;

  bool get canEditPrices =>
      can(AppFeature.prices, action: AppAction.edit) ==
      PermissionDecision.allowed;

  bool get canApplyDiscounts =>
      can(AppFeature.discount, action: AppAction.apply) ==
      PermissionDecision.allowed;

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
