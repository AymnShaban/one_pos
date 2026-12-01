import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/theme/app_font_scale.dart';
import 'package:one_pos/core/widgets/gradient_app_bar.dart';

void main() {
  Widget host(Widget home) => ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    fontSizeResolver: AppFontScale.resolveSp,
    builder: (_, __) => MaterialApp(home: home),
  );

  Future<void> pushReport(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: (_) => page)),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('back button closes the screen and returns to the previous one', (
    tester,
  ) async {
    await pushReport(
      tester,
      Builder(
        builder: (context) => Scaffold(
          appBar: GradientAppBar(
            title: 'Report',
            subtitle: 'Sub',
            onBack: () => Navigator.of(context).maybePop(),
          ),
        ),
      ),
    );
    expect(find.text('Report'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();

    expect(find.text('Report'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('renders the accent icon and no back button without onBack', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const Scaffold(
          appBar: GradientAppBar(
            title: 'Report',
            accentIcon: AppBarAccentIcon(icon: Icons.receipt_long),
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.receipt_long), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_ios_new), findsNothing);
  });

  testWidgets('long title and subtitle never overflow a narrow screen', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      host(
        Scaffold(
          appBar: GradientAppBar(
            title: 'A very long report title ' * 4,
            subtitle: 'A very long customer account name ' * 4,
            onBack: () {},
            accentIcon: const AppBarAccentIcon(icon: Icons.inventory_2),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
