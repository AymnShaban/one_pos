import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/settings/settings_imports.dart';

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
              const SettingsTile(
                icon: Icons.person_outline_rounded,
                iconColor: Colors.blue,
                title: 'Username',
                subtitle: 'cashier01',
              ),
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
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
  });
}
