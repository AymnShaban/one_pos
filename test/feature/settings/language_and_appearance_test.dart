import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/constant/app_colors.dart';
import 'package:one_pos/core/local/hive_service_impl.dart';
import 'package:one_pos/core/localization/locale_rebuild_scope.dart';
import 'package:one_pos/core/theme/app_font_scale.dart';
import 'package:one_pos/core/theme/light_theme.dart';
import 'package:one_pos/core/widgets/feedback/feedback.dart';
import 'package:one_pos/feature/auth/data_source/auth_data_source.dart';
import 'package:one_pos/feature/main/settings/settings_imports.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// AuthDataSource is only used by the reset-activation flow, never here.
class _NoopAuth implements AuthDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A page BELOW Settings in the navigation stack whose build never reads the
/// locale itself — used to prove no screen keeps stale strings.
class _StaleProbe extends StatelessWidget {
  const _StaleProbe();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Text('settings.title'.tr(), key: const ValueKey('probe_text')),
          Builder(
            builder: (ctx) => TextButton(
              key: const ValueKey('open_settings'),
              onPressed: () {
                final bloc = ctx.read<SettingsBloc>();
                Navigator.of(ctx).push(
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: bloc,
                      child: const SettingsTab(),
                    ),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _pumpApp(
  WidgetTester tester, {
  Locale start = const Locale('ar'),
  Size size = const Size(411, 891),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final app = EasyLocalization(
    supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
    path: 'assets/translation',
    fallbackLocale: const Locale('ar'),
    startLocale: start,
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      fontSizeResolver: AppFontScale.resolveSp,
      builder: (context, _) {
        return MaterialApp(
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          theme: AppThemeData.light(context),
          // Same composition as main.dart.
          builder: (context, child) =>
              AppTextScaleScope(child: LocaleRebuildScope(child: child!)),
          home: BlocProvider(
            create: (_) => SettingsBloc(
              hiveService: HiveServiceImpl.instance,
              authDataSource: _NoopAuth(),
            ),
            child: const _StaleProbe(),
          ),
        );
      },
    ),
  );

  await tester.runAsync(() async {
    await tester.pumpWidget(app);
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pumpAndSettle();
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('open_settings')));
  await tester.pumpAndSettle();
}

Future<void> _pickLanguage(WidgetTester tester, String code) async {
  // the language row is near the top: scroll back up if needed
  await tester.dragUntilVisible(
    find.byKey(const ValueKey('settings_language_tile')),
    find.byKey(const ValueKey('settings_list')),
    const Offset(0, 300),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('settings_language_tile')));
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    await tester.tap(find.byKey(ValueKey('language_option_$code')));
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pumpAndSettle();
}

TextDirection _dirOf(WidgetTester tester, Finder f) =>
    Directionality.of(tester.element(f));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // No platform channel in tests: give SettingsBloc a real-shaped version.
    PackageInfo.setMockInitialValues(
      appName: 'one_pos',
      packageName: 'one_pos',
      version: '1.0.1',
      buildNumber: '4',
      buildSignature: '',
    );
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('Responsive font scale (Part B)', () {
    test('phone stays at/below design size, tablet/large enlarge', () {
      expect(AppFontScale.forShortestSide(360), closeTo(0.96, 0.001));
      expect(AppFontScale.forShortestSide(411), 1.0);
      expect(AppFontScale.forShortestSide(300), 0.92);
      expect(AppFontScale.forShortestSide(600), 1.15);
      expect(AppFontScale.forShortestSide(768), 1.15);
      expect(AppFontScale.forShortestSide(1024), 1.25);
    });

    test('system text scale is clamped; in-range changes respected', () {
      expect(AppTextScaleScope.effectiveScale(1.0), 1.0);
      expect(AppTextScaleScope.effectiveScale(2.0), 1.25);
      expect(AppTextScaleScope.effectiveScale(0.5), 0.9);
      expect(AppTextScaleScope.effectiveScale(1.1), closeTo(1.1, 1e-9));
    });

    for (final (width, factor) in [
      (411.0, 1.0),
      (768.0, 1.15),
      (1280.0, 1.25),
    ]) {
      testWidgets('${width.toInt()}dp: .sp scales by device class only', (
        tester,
      ) async {
        SharedPreferences.setMockInitialValues({});
        await EasyLocalization.ensureInitialized();
        await _pumpApp(
          tester,
          start: const Locale('en'),
          size: Size(width, width < 600 ? 891 : 1024),
        );
        final ctx = tester.element(find.byKey(const ValueKey('probe_text')));
        // root scaler: only the (clamped) system scale, no user factor
        expect(MediaQuery.textScalerOf(ctx).scale(10) / 10, closeTo(1, 1e-9));
        expect(14.sp, closeTo(14 * factor, 1e-9));
      });
    }
  });

  group('Language switch (Part D)', () {
    testWidgets(
      'picker lists ar/en/fr natively; switching flips text + direction, '
      'including the page below in the stack',
      (tester) async {
        await _pumpApp(tester, start: const Locale('ar'));

        expect(find.text('الإعدادات'), findsOneWidget); // probe, Arabic
        await _openSettings(tester);
        expect(
          _dirOf(tester, find.byKey(const ValueKey('settings_list'))),
          TextDirection.rtl,
        );

        // Picker shows all three languages in their native names.
        await tester.tap(find.byKey(const ValueKey('settings_language_tile')));
        await tester.pumpAndSettle();
        for (final name in ['العربية', 'English', 'Français']) {
          expect(find.text(name), findsWidgets, reason: name);
        }
        final arOption = tester.widget<Semantics>(
          find
              .ancestor(
                of: find.byKey(const ValueKey('language_option_ar')),
                matching: find.byType(Semantics),
              )
              .first,
        );
        expect(arOption.properties.selected, isTrue);
        Navigator.of(tester.element(find.text('Français'))).pop();
        await tester.pumpAndSettle();

        // → French: LTR, French strings, badge updated.
        await _pickLanguage(tester, 'fr');
        expect(
          _dirOf(tester, find.byKey(const ValueKey('settings_list'))),
          TextDirection.ltr,
        );
        expect(find.text('Langue'), findsOneWidget);
        expect(find.text('Préférences'), findsOneWidget);

        // → English
        await _pickLanguage(tester, 'en');
        expect(find.text('Language'), findsOneWidget);
        expect(find.text('Preferences'), findsOneWidget);

        // The page underneath (built before the switch) is not stale.
        Navigator.of(
          tester.element(find.byKey(const ValueKey('settings_list'))),
        ).pop();
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(find.byKey(const ValueKey('probe_text'))).data,
          'Settings',
        );
        expect(
          _dirOf(tester, find.byKey(const ValueKey('probe_text'))),
          TextDirection.ltr,
        );

        // Back to Arabic → RTL again.
        await _openSettings(tester);
        await _pickLanguage(tester, 'ar');
        expect(
          _dirOf(tester, find.byKey(const ValueKey('settings_list'))),
          TextDirection.rtl,
        );
        expect(find.text('اللغة'), findsOneWidget);
      },
    );

    testWidgets('the chosen language is saved and restored on next start', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      await _pumpApp(tester, start: const Locale('ar'));
      await _openSettings(tester);
      await _pickLanguage(tester, 'fr');

      final sp = await SharedPreferences.getInstance();
      expect(sp.getString('locale'), 'fr');

      // Simulated restart: re-init reads the saved locale, which wins over
      // the start locale.
      await tester.runAsync(EasyLocalization.ensureInitialized);
      await tester.pumpWidget(const SizedBox());
      await _pumpApp(tester, start: const Locale('ar'));
      expect(find.text('Paramètres'), findsOneWidget); // probe text, French
    });
  });

  group('Settings without the text-size control', () {
    testWidgets('no Appearance / text-size UI is rendered', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      await _pumpApp(tester, start: const Locale('en'));
      await _openSettings(tester);
      await tester.drag(
        find.byKey(const ValueKey('settings_list')),
        const Offset(0, -2000),
      );
      await tester.pumpAndSettle();
      expect(find.text('Text size'), findsNothing);
      expect(find.text('Appearance'), findsNothing);
      expect(find.textContaining('settings.'), findsNothing); // no raw keys
      expect(find.byKey(const ValueKey('text_size_preview')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('Settings layout', () {
    for (final w in [360.0, 411.0, 600.0, 768.0, 1024.0]) {
      for (final locale in const [Locale('ar'), Locale('en'), Locale('fr')]) {
        testWidgets('${w.toInt()}dp, ${locale.languageCode}: no overflow', (
          tester,
        ) async {
          SharedPreferences.setMockInitialValues({});
          await EasyLocalization.ensureInitialized();
          await _pumpApp(tester, start: locale, size: Size(w, 900));
          await _openSettings(tester);
          // scroll through the whole list
          await tester.drag(
            find.byKey(const ValueKey('settings_list')),
            const Offset(0, -2000),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          // content capped at 720 on tablets
          expect(
            tester.getSize(find.byKey(const ValueKey('settings_list'))).width,
            lessThanOrEqualTo(720),
          );
        });
      }
    }
  });

  group('Feedback helpers (Part A)', () {
    testWidgets(
      'AppSnackBar uses AppColors per type and replaces the previous',
      (tester) async {
        final messengerKey = GlobalKey<ScaffoldMessengerState>();
        await tester.pumpWidget(
          MaterialApp(
            scaffoldMessengerKey: messengerKey,
            home: const Scaffold(body: SizedBox()),
          ),
        );
        final ctx = tester.element(find.byType(Scaffold));
        for (final t in AppSnackBarType.values) {
          final bar = AppSnackBar.build('m', type: t);
          expect(bar.backgroundColor, AppSnackBar.palette(t).bg);
        }
        expect(AppSnackBar.palette(AppSnackBarType.error).bg, AppColors.redBg);
        expect(
          AppSnackBar.palette(AppSnackBarType.success).fg,
          AppColors.green,
        );

        AppSnackBar.show(ctx, 'first', type: AppSnackBarType.error);
        await tester.pump();
        AppSnackBar.show(ctx, 'second', type: AppSnackBarType.success);
        await tester.pumpAndSettle();
        expect(find.text('second'), findsOneWidget);
        expect(find.text('first'), findsNothing);
        expect(find.byKey(const ValueKey('app_snack_success')), findsOneWidget);
      },
    );

    testWidgets('AppDialog.confirm resolves true/false and is width-capped', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late BuildContext ctx;
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, _) => MaterialApp(
            theme: AppThemeData.light(context),
            home: Builder(
              builder: (c) {
                ctx = c;
                return const Scaffold();
              },
            ),
          ),
        ),
      );
      bool? result;
      AppDialog.confirm(
        ctx,
        title: 'T',
        message: 'M',
        confirmLabel: 'Yes',
        cancelLabel: 'No',
      ).then((v) => result = v);
      await tester.pumpAndSettle();
      expect(
        tester
            .getSize(
              find
                  .descendant(
                    of: find.byKey(const ValueKey('app_confirm_dialog')),
                    matching: find.byType(Material),
                  )
                  .first,
            )
            .width,
        lessThanOrEqualTo(AppThemeData.dialogMaxWidth),
      );
      await tester.tap(find.byKey(const ValueKey('app_dialog_confirm')));
      await tester.pumpAndSettle();
      expect(result, isTrue);

      AppDialog.confirm(
        ctx,
        title: 'T',
        confirmLabel: 'Yes',
        cancelLabel: 'No',
      ).then((v) => result = v);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('app_dialog_cancel')));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });
  });
}
