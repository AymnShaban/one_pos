import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/session/session_navigation.dart';
import 'package:one_pos/core/widgets/language/custom_language.dart';

void main() {
  testWidgets('logout navigation clears all protected routes', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: NavigationService.navigatorKey,
        home: const Scaffold(body: Text('LOGIN')),
      ),
    );

    final nav = NavigationService.navigatorKey.currentState!;

    nav.push(
      MaterialPageRoute(builder: (_) => const Scaffold(body: Text('MAIN'))),
    );
    await tester.pumpAndSettle();
    nav.push(
      MaterialPageRoute(builder: (_) => const Scaffold(body: Text('SETTINGS'))),
    );
    await tester.pumpAndSettle();
    expect(find.text('SETTINGS'), findsOneWidget);

    resetNavigationTo(
      NavigationService.navigatorKey,
      () => MaterialPageRoute(
        builder: (_) => const Scaffold(body: Text('LOGIN2')),
      ),
    );
    tester.binding.scheduleFrame();
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('LOGIN2'), findsOneWidget);
    expect(find.text('SETTINGS'), findsNothing);
    expect(find.text('MAIN'), findsNothing);

    expect(nav.canPop(), isFalse);
  });
}
