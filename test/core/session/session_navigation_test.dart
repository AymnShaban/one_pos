import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/widgets/custom_language.dart';

/// Verifies the navigation contract the centralized logout relies on:
/// `pushAndRemoveUntil(Login, (route) => false)` removes EVERY protected route
/// from the stack, so nothing stays reachable with stale auth via back nav.
void main() {
  testWidgets('logout navigation clears all protected routes', (tester) async {
    await tester.pumpWidget(MaterialApp(
      navigatorKey: NavigationService.navigatorKey,
      home: const Scaffold(body: Text('LOGIN')),
    ));

    final nav = NavigationService.navigatorKey.currentState!;

    // Simulate a logged-in stack: Main → Settings pushed over Login.
    nav.push(MaterialPageRoute(
        builder: (_) => const Scaffold(body: Text('MAIN'))));
    await tester.pumpAndSettle();
    nav.push(MaterialPageRoute(
        builder: (_) => const Scaffold(body: Text('SETTINGS'))));
    await tester.pumpAndSettle();
    expect(find.text('SETTINGS'), findsOneWidget);

    // The logout navigation: replace the whole stack with Login.
    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const Scaffold(body: Text('LOGIN2'))),
      (route) => false,
    );
    await tester.pumpAndSettle();

    expect(find.text('LOGIN2'), findsOneWidget);
    expect(find.text('SETTINGS'), findsNothing);
    expect(find.text('MAIN'), findsNothing);

    // Nothing left to pop back to a protected screen.
    expect(nav.canPop(), isFalse);
  });
}
