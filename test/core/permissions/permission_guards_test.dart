import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/permissions/permissions.dart';
import 'package:one_pos/features/auth/data/models/user_model.dart';

UserModel buildUser({bool full = false, bool showPrice = false}) => UserModel(
  userId: 1,
  userName: 'u',
  fullUserName: 'User',
  token: 't',
  fullAccess: full,
  showPrice: showPrice,
);

void registerService(UserModel? user) {
  GetIt.I.registerSingleton<PermissionService>(
    PermissionService(userReader: () => user),
  );
}

Widget host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  tearDown(() async {
    await GetIt.I.reset();
  });

  group('PriceGuard', () {
    testWidgets('shows the price when the user may see prices', (tester) async {
      registerService(buildUser(showPrice: true));
      await tester.pumpWidget(host(const PriceGuard(child: Text('100.00'))));
      expect(find.text('100.00'), findsOneWidget);
      expect(find.text('•••'), findsNothing);
    });

    testWidgets('masks the price when prices are hidden', (tester) async {
      registerService(buildUser(showPrice: false));
      await tester.pumpWidget(host(const PriceGuard(child: Text('100.00'))));
      expect(find.text('100.00'), findsNothing);
      expect(find.text('•••'), findsOneWidget);
    });

    testWidgets('full access always shows prices', (tester) async {
      registerService(buildUser(full: true, showPrice: false));
      await tester.pumpWidget(host(const PriceGuard(child: Text('100.00'))));
      expect(find.text('100.00'), findsOneWidget);
    });

    testWidgets('no registered service → does not hide (safe default)', (
      tester,
    ) async {
      await tester.pumpWidget(host(const PriceGuard(child: Text('100.00'))));
      expect(find.text('100.00'), findsOneWidget);
    });
  });

  group('PermissionGuard', () {
    testWidgets('verified denial hides the child', (tester) async {
      registerService(buildUser(showPrice: false));
      await tester.pumpWidget(
        host(
          const PermissionGuard(
            feature: AppFeature.prices,
            denied: Text('NO ACCESS'),
            child: Text('SECRET'),
          ),
        ),
      );
      expect(find.text('SECRET'), findsNothing);
      expect(find.text('NO ACCESS'), findsOneWidget);
    });

    testWidgets('allowed feature shows the child', (tester) async {
      registerService(buildUser(showPrice: true));
      await tester.pumpWidget(
        host(
          const PermissionGuard(
            feature: AppFeature.prices,
            denied: Text('NO ACCESS'),
            child: Text('SECRET'),
          ),
        ),
      );
      expect(find.text('SECRET'), findsOneWidget);
    });

    testWidgets('unknownContract feature shows the child (no false block)', (
      tester,
    ) async {
      registerService(buildUser(showPrice: false));
      await tester.pumpWidget(
        host(
          const PermissionGuard(
            feature: AppFeature.accountingEntries,
            denied: Text('NO ACCESS'),
            child: Text('ENTRIES'),
          ),
        ),
      );
      expect(find.text('ENTRIES'), findsOneWidget);
      expect(find.text('NO ACCESS'), findsNothing);
    });
  });
}
