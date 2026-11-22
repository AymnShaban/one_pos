import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/permissions/permissions.dart';
import 'package:one_pos/feature/auth/models/user_model.dart';

/// Builds a UserModel with only the permission-relevant fields set.
UserModel buildUser({
  bool full = false,
  bool showPrice = false,
  List<String> branchesList = const [],
  String branchesCsv = '',
  List<String> storesList = const [],
  String storesCsv = '',
  int? employeeId,
  String accessPermission = '',
}) {
  return UserModel(
    userId: 1,
    userName: 'u',
    fullUserName: 'User',
    token: 'token',
    employeeId: employeeId,
    fullAccess: full,
    showPrice: showPrice,
    accessPermission: accessPermission,
    userBranchesList: branchesList,
    userBranches: branchesCsv,
    userStoresList: storesList,
    userStores: storesCsv,
  );
}

PermissionService serviceFor(UserModel? user) =>
    PermissionService(userReader: () => user);

void main() {
  group('UserPermissions parsing', () {
    test('merges typed branch list and CSV, ignores malformed tokens', () {
      final p = UserPermissions.fromUser(
        buildUser(branchesList: ['1', 'abc', ''], branchesCsv: '2, x ,3'),
      );
      expect(p.allowedBranchIds, {1, 2, 3});
      expect(p.isAuthenticated, isTrue);
    });

    test('null user yields a guest snapshot', () {
      const p = UserPermissions.guest();
      expect(p.isAuthenticated, isFalse);
      expect(p.canSeePrices, isFalse);
      expect(p.allowedBranchIds, isEmpty);
    });

    test('empty branch allow-list means unrestricted (no regression)', () {
      final p = UserPermissions.fromUser(buildUser());
      expect(p.isBranchAllowed(999), isTrue);
    });
  });

  group('Full-access user', () {
    final svc = serviceFor(buildUser(full: true, showPrice: false));
    test('sees prices and passes every verified rule', () {
      expect(svc.isFullAccess, isTrue);
      expect(svc.canSeePrices, isTrue);
      expect(svc.can(AppFeature.prices), PermissionDecision.allowed);
      expect(svc.can(AppFeature.accountingEntries), PermissionDecision.allowed);
      expect(svc.isBranchAllowed(42), isTrue);
    });
  });

  group('Restricted manager (showPrice true, branches 1,2)', () {
    final svc = serviceFor(
      buildUser(showPrice: true, branchesList: ['1', '2']),
    );
    test('can see prices', () {
      expect(svc.canSeePrices, isTrue);
      expect(svc.can(AppFeature.prices), PermissionDecision.allowed);
    });
    test('branch scope enforced', () {
      expect(svc.can(AppFeature.branchSelection, branchId: 1),
          PermissionDecision.allowed);
      expect(svc.can(AppFeature.branchSelection, branchId: 3),
          PermissionDecision.denied);
      expect(svc.isDenied(AppFeature.branchSelection, branchId: 3), isTrue);
    });
    test('unmapped feature returns unknownContract but is allowed by default',
        () {
      expect(svc.can(AppFeature.accountingEntries),
          PermissionDecision.unknownContract);
      expect(svc.allows(AppFeature.accountingEntries), isTrue);
    });
  });

  group('Cashier with showPrice disabled (branch 5)', () {
    final svc = serviceFor(buildUser(showPrice: false, branchesList: ['5']));
    test('prices are a verified denial', () {
      expect(svc.canSeePrices, isFalse);
      expect(svc.can(AppFeature.prices), PermissionDecision.denied);
      expect(svc.isDenied(AppFeature.prices), isTrue);
      expect(svc.allows(AppFeature.prices), isFalse);
    });
    test('branch scope enforced', () {
      expect(svc.isBranchAllowed(5), isTrue);
      expect(svc.isBranchAllowed(9), isFalse);
    });
  });

  group('Accountant (showPrice true, no branch scope)', () {
    final svc = serviceFor(buildUser(showPrice: true));
    test('prices allowed, branches unrestricted, entries unknownContract', () {
      expect(svc.can(AppFeature.prices), PermissionDecision.allowed);
      expect(svc.isBranchAllowed(7), isTrue);
      expect(svc.can(AppFeature.accountingEntries),
          PermissionDecision.unknownContract);
    });
  });

  group('Missing / empty permissions', () {
    test('default user: authenticated, no prices, unmapped features allowed',
        () {
      final svc = serviceFor(buildUser());
      expect(svc.isAuthenticated, isTrue);
      expect(svc.canSeePrices, isFalse);
      expect(svc.can(AppFeature.prices), PermissionDecision.denied);
      expect(svc.allows(AppFeature.pos), isTrue); // unknownContract ⇒ allow
    });

    test('guest (no user): authenticated features denied', () {
      final svc = serviceFor(null);
      expect(svc.isAuthenticated, isFalse);
      expect(svc.canSeePrices, isFalse);
      expect(svc.can(AppFeature.pos), PermissionDecision.denied);
      expect(svc.allows(AppFeature.pos), isFalse);
      expect(svc.can(AppFeature.prices), PermissionDecision.denied);
    });
  });

  group('User switching / refresh', () {
    test('refresh() rebuilds the snapshot for the new user', () {
      UserModel? current = buildUser(showPrice: true, branchesList: ['1']);
      final svc = PermissionService(userReader: () => current);

      expect(svc.canSeePrices, isTrue);
      expect(svc.isBranchAllowed(1), isTrue);
      expect(svc.isBranchAllowed(2), isFalse);

      // Switch user WITHOUT refresh → stale snapshot still reflects user A.
      current = buildUser(showPrice: false, branchesList: ['2']);
      expect(svc.canSeePrices, isTrue);
      expect(svc.isBranchAllowed(1), isTrue);

      // Refresh → snapshot now reflects user B.
      svc.refresh();
      expect(svc.canSeePrices, isFalse);
      expect(svc.isBranchAllowed(2), isTrue);
      expect(svc.isBranchAllowed(1), isFalse);
    });

    test('logout (reader returns null) drops to guest on refresh', () {
      UserModel? current = buildUser(showPrice: true);
      final svc = PermissionService(userReader: () => current);
      expect(svc.isAuthenticated, isTrue);

      current = null;
      svc.refresh();
      expect(svc.isAuthenticated, isFalse);
      expect(svc.canSeePrices, isFalse);
    });

    test('a throwing reader degrades safely to guest', () {
      final svc = PermissionService(
        userReader: () => throw StateError('hive not ready'),
      );
      expect(svc.isAuthenticated, isFalse);
      expect(svc.canSeePrices, isFalse);
    });
  });

  group('filterBranchIds', () {
    test('keeps only authorized ids for a scoped user', () {
      final svc = serviceFor(buildUser(branchesList: ['1', '2']));
      expect(svc.filterBranchIds([1, 2, 3, 4]), [1, 2]);
    });
    test('passes everything through for full access', () {
      final svc = serviceFor(buildUser(full: true));
      expect(svc.filterBranchIds([1, 9, 99]), [1, 9, 99]);
    });
  });
}
