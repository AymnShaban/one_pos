import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/feature/main/settings/settings_imports.dart';

/// Component-level render tests for the redesigned Settings building blocks in
/// both layout directions. (Full-screen widget tests need the EasyLocalization
/// asset harness; the screen's data mapping and localization keys are covered
/// by settings_model_test / settings_localization_test.)
Widget harness(TextDirection dir) => ScreenUtilInit(
  designSize: const Size(375, 812),
  builder: (context, child) => MaterialApp(
    home: Directionality(
      textDirection: dir,
      child: Scaffold(
        body: SingleChildScrollView(
          child: SettingsSection(
            title: 'Account',
            tiles: [
              // Display-only row (no onTap) → must NOT show a chevron.
              const SettingsTile(
                icon: Icons.person_outline_rounded,
                iconColor: Colors.blue,
                title: 'Username',
                subtitle: 'cashier01',
              ),
              // Interactive row → shows a chevron.
              SettingsTile(
                icon: Icons.language_rounded,
                iconColor: Colors.green,
                title: 'Language',
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('renders settings section in LTR', (tester) async {
    await tester.pumpWidget(harness(TextDirection.ltr));
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
  });

  testWidgets('renders settings section in RTL', (tester) async {
    await tester.pumpWidget(harness(TextDirection.rtl));
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('only interactive tiles show a chevron (no fake buttons)', (
    tester,
  ) async {
    await tester.pumpWidget(harness(TextDirection.ltr));
    // Exactly one chevron — for the tappable "Language" row, not the
    // display-only "Username" row.
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
  });
}
