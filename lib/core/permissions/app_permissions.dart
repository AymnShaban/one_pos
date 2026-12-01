library;

enum AppFeature {
  pos,
  salesInvoice,
  discount,
  prices,
  customerAccounts,
  supplierAccounts,
  accountingEntries,
  invoiceCollection,
  stockTaking,
  reports,
  branchSelection,
  storeSelection,
  settings,
}

enum AppAction { view, create, edit, delete, approve, apply }

enum PermissionDecision { allowed, denied, unknownContract }

extension PermissionDecisionX on PermissionDecision {
  bool get permits => this != PermissionDecision.denied;

  bool get isBlocked => this == PermissionDecision.denied;
}
