import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'app_permissions.dart';
import 'permission_service.dart';

/// Resolves the registered [PermissionService], or `null` if DI isn't ready
/// (e.g. isolated widget tests that didn't register it). Callers treat a null
/// service as "no restrictions" so nothing crashes when permissions are absent.
PermissionService? get appPermissionsOrNull {
  try {
    if (GetIt.I.isRegistered<PermissionService>()) {
      return GetIt.I<PermissionService>();
    }
  } catch (_) {
    /* GetIt not initialized */
  }
  return null;
}

/// Wraps any price / cost / total widget and hides it when the current user is
/// not allowed to see prices (`showPrice == false` and not full-access).
///
/// This is the reusable primitive for the whole app — route every on-screen
/// amount through it instead of scattering `if (canSeePrices)` checks.
class PriceGuard extends StatelessWidget {
  final Widget child;

  /// Shown in place of [child] when prices are hidden. Defaults to a neutral
  /// masked indicator so layout/height stays stable.
  final Widget? replacement;

  const PriceGuard({super.key, required this.child, this.replacement});

  @override
  Widget build(BuildContext context) {
    final service = appPermissionsOrNull;
    // No service registered → don't hide anything (safe for tests/boot).
    final canSee = service?.canSeePrices ?? true;
    if (canSee) return child;
    return replacement ?? const _MaskedAmount();
  }
}

class _MaskedAmount extends StatelessWidget {
  const _MaskedAmount();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).disabledColor;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.lock_outline, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          '•••',
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

/// Gates a navigation item, screen section, or action-bearing widget by a
/// [feature]/[action]. Shows [child] unless the permission is a *verified*
/// denial (role / price / branch-store scope); `unknownContract` still shows
/// the child by design (see [PermissionDecision]). When denied it renders
/// [denied] (default: nothing).
///
/// NOTE: hiding a widget is never the only line of defense — the owning
/// Cubit/Manager and ultimately the backend must also reject the operation.
/// This widget is the UI half of that enforcement.
class PermissionGuard extends StatelessWidget {
  final AppFeature feature;
  final AppAction action;
  final int? branchId;
  final int? storeId;
  final Widget child;
  final Widget denied;

  const PermissionGuard({
    super.key,
    required this.feature,
    required this.child,
    this.action = AppAction.view,
    this.branchId,
    this.storeId,
    this.denied = const SizedBox.shrink(),
  });

  @override
  Widget build(BuildContext context) {
    final service = appPermissionsOrNull;
    if (service == null) return child; // DI not ready → don't block.
    final blocked = service.isDenied(
      feature,
      action: action,
      branchId: branchId,
      storeId: storeId,
    );
    return blocked ? denied : child;
  }
}
