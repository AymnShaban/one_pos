import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/theme/app_font_scale.dart';
import 'package:one_pos/core/widgets/report/report_widgets.dart';

void main() {
  Widget host(Widget home) => ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    fontSizeResolver: AppFontScale.resolveSp,
    builder: (_, __) => MaterialApp(home: home),
  );

  Future<void> open(
    WidgetTester tester,
    Widget page, {
    void Function(Object?)? onResult,
  }) async {
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  final result = await Navigator.of(
                    context,
                  ).push<Object?>(MaterialPageRoute(builder: (_) => page));
                  onResult?.call(result);
                },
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

  testWidgets('back button pops to the previous screen by default', (
    tester,
  ) async {
    await open(
      tester,
      const Scaffold(
        appBar: ReportAppBar(
          title: 'Account Statement',
          subtitle: 'Select accounts',
          icon: Icons.account_balance_wallet,
        ),
      ),
    );
    expect(find.text('Account Statement'), findsOneWidget);
    expect(find.byIcon(Icons.account_balance_wallet), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();

    expect(find.text('Account Statement'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a custom onBack can return a result to the caller', (
    tester,
  ) async {
    Object? result;
    await open(
      tester,
      Builder(
        builder: (context) => Scaffold(
          appBar: ReportAppBar(
            title: 'Advanced',
            icon: Icons.tune,
            onBack: () => Navigator.of(context).pop('applied'),
          ),
        ),
      ),
      onResult: (r) => result = r,
    );

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();

    expect(result, 'applied');
  });

  testWidgets('a blank subtitle is dropped and the bar is compact', (
    tester,
  ) async {
    const bar = ReportAppBar(title: 'Report', subtitle: '  ', icon: Icons.tune);
    await tester.pumpWidget(host(const Scaffold(appBar: bar)));

    expect(
      bar.preferredSize.height,
      const ReportAppBar(
        title: 'Report',
        icon: Icons.tune,
      ).preferredSize.height,
    );
    expect(find.text('  '), findsNothing);
  });

  testWidgets('title and subtitle never overflow a landscape phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(800, 360);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      host(
        Scaffold(
          appBar: ReportAppBar(
            title: 'Account Statement',
            subtitle: 'A long customer account name ' * 3,
            icon: Icons.account_balance_wallet,
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Account Statement'), findsOneWidget);
  });
}
