import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'app_permissions.dart';
import 'permission_service.dart';

PermissionService? get appPermissionsOrNull {
  try {
    if (GetIt.I.isRegistered<PermissionService>()) {
      return GetIt.I<PermissionService>();
    }
  } catch (_) {}
  return null;
}

const String kMaskedPrice = '•••';

bool get appCanSeePrices => appPermissionsOrNull?.canSeePrices ?? true;

String guardedPrice(String value) => appCanSeePrices ? value : kMaskedPrice;

class PriceGuard extends StatelessWidget {
  final Widget child;

  final Widget? replacement;

  const PriceGuard({super.key, required this.child, this.replacement});

  @override
  Widget build(BuildContext context) {
    if (appCanSeePrices) return child;
    return replacement ?? const _MaskedAmount();
  }
}

class _MaskedAmount extends StatelessWidget {
  const _MaskedAmount();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).disabledColor;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            '•••',
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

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
    if (service == null) return child;
    final blocked = service.isDenied(
      feature,
      action: action,
      branchId: branchId,
      storeId: storeId,
    );
    return blocked ? denied : child;
  }
}
