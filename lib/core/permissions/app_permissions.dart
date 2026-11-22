/// Phase-01 RBAC — permission vocabulary.
///
/// These enums are the *framework* surface the whole app checks against. They
/// are intentionally broad so navigation, screens and business actions all
/// speak the same language.
///
/// IMPORTANT — not every feature below can be *enforced* yet. The ERP login
/// response carries an opaque `accessPermission` string whose encoding is not
/// documented anywhere in this codebase, so feature/action gating that would
/// depend on it returns [PermissionDecision.unknownContract] instead of a
/// guessed allow/deny. See `QA_PHASE_01_RBAC.md` (BLOCKER-1). The decisions we
/// *can* ground on verified login fields (`fullAccess`, `showPrice`,
/// `userBranchesList`, `userStoresList`) are enforced for real.
library;

/// A protected area or capability of the app.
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

/// The kind of operation being attempted on a feature.
enum AppAction { view, create, edit, delete, approve, apply }

/// Result of a permission query.
///
/// * [allowed] — a verified rule grants access.
/// * [denied]  — a verified rule (role, price flag, branch/store scope, or
///   "not authenticated") blocks access. This is a real, defensible deny.
/// * [unknownContract] — no verified rule applies and the ERP permission
///   contract needed to decide is not available. Callers treat this as a
///   **safe default = allow** so authorized users keep working (no regression),
///   while the gap is tracked as a backend blocker. Never present this as a
///   guaranteed grant.
enum PermissionDecision { allowed, denied, unknownContract }

extension PermissionDecisionX on PermissionDecision {
  /// Whether the caller should let the operation proceed. `unknownContract`
  /// proceeds by design (see enum docs) — only a verified [denied] blocks.
  bool get permits => this != PermissionDecision.denied;

  /// True only for a verified, role-based denial.
  bool get isBlocked => this == PermissionDecision.denied;
}
