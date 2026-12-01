import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/localization/app_languages.dart';
import 'package:one_pos/core/localization/locale_rebuild_scope.dart';
import 'package:one_pos/core/storage/hive/hive_service_impl.dart';
import 'package:one_pos/core/theme/app_font_scale.dart';
import 'package:one_pos/core/theme/light_theme.dart';
import 'package:one_pos/core/utils/context_extension.dart';
import 'package:one_pos/features/auth/data/datasources/auth_data_source.dart';
import 'package:one_pos/features/settings/settings_imports.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_app.dart' show currentLocale, pumpUntilReady;

class _NoopAuth implements AuthDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

String _text(String lang, String key) {
  Object? node = jsonDecode(
    File('assets/translation/$lang.json').readAsStringSync(),
  );
  for (final part in key.split('.')) {
    node = (node as Map<String, dynamic>)[part];
  }
  return node as String;
}

class _Probe extends StatelessWidget {
  const _Probe();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Builder(
      builder: (ctx) => Column(
        children: [
          Text('settings.title'.tr(), key: const ValueKey('probe_text')),
          Text(ctx.isRtl ? 'rtl' : 'ltr', key: const ValueKey('probe_rtl')),
          TextButton(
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
        ],
      ),
    ),
  );
}

Future<void> _pump(WidgetTester tester, Locale start) async {
  tester.view.physicalSize = const Size(411, 891);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = EasyLocalization(
    supportedLocales: AppLanguages.supported,
    path: 'assets/translation',
    fallbackLocale: const Locale('ar'),
    useFallbackTranslations: true,
    startLocale: start,
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      fontSizeResolver: AppFontScale.resolveSp,
      builder: (context, _) => MaterialApp(
        locale: context.locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: context.localizationDelegates,
        theme: AppThemeData.light(context),
        builder: (context, child) =>
            AppTextScaleScope(child: LocaleRebuildScope(child: child!)),
        home: BlocProvider(
          create: (_) => SettingsBloc(
            hiveService: HiveServiceImpl.instance,
            authDataSource: _NoopAuth(),
          ),
          child: const _Probe(),
        ),
      ),
    ),
  );
  await tester.runAsync(() => tester.pumpWidget(app));
  await pumpUntilReady(tester, () => find.byType(_Probe).evaluate().isNotEmpty);
  await tester.pumpAndSettle();
}

Future<void> _pick(WidgetTester tester, String code) async {
  await tester.tap(find.byKey(const ValueKey('open_settings')));
  await tester.pumpAndSettle();
  await tester.dragUntilVisible(
    find.byKey(const ValueKey('settings_language_tile')),
    find.byKey(const ValueKey('settings_list')),
    const Offset(0, 300),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('settings_language_tile')));
  await tester.pumpAndSettle();
  final option = find.byKey(ValueKey('language_option_$code'));
  await tester.ensureVisible(option);
  await tester.pumpAndSettle();
  await tester.runAsync(() => tester.tap(option));
  await pumpUntilReady(
    tester,
    () => currentLocale(tester).languageCode == code,
  );
  await tester.pumpAndSettle();
}

TextDirection _dir(WidgetTester tester, Finder f) =>
    Directionality.of(tester.element(f));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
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

  test('six locales are registered with native names and directions', () {
    expect(AppLanguages.supported.map((l) => l.languageCode), [
      'en',
      'ar',
      'fr',
      'fa',
      'ur',
      'hi',
    ]);
    expect(AppLanguages.nativeNames['fa'], 'فارسی');
    expect(AppLanguages.nativeNames['ur'], 'اردو');
    expect(AppLanguages.nativeNames['hi'], 'हिन्दी');
    for (final code in ['ar', 'fa', 'ur']) {
      expect(AppLanguages.directionOf(code), TextDirection.rtl, reason: code);
    }
    for (final code in ['en', 'fr', 'hi']) {
      expect(AppLanguages.directionOf(code), TextDirection.ltr, reason: code);
    }
    expect(
      File('lib/main.dart').readAsStringSync(),
      contains('supportedLocales: AppLanguages.supported'),
    );
  });

  test('new languages never reach the backend as unsupported codes', () {
    expect(AppLanguages.backendCode('ar'), 'ar');
    expect(AppLanguages.backendCode('fr'), 'fr');
    for (final code in ['fa', 'ur', 'hi']) {
      expect(AppLanguages.backendCode(code), 'en', reason: code);
    }
  });

  for (final (code, dir) in const [
    ('fa', TextDirection.rtl),
    ('ur', TextDirection.rtl),
    ('hi', TextDirection.ltr),
  ]) {
    testWidgets('switching to $code translates the UI and sets ${dir.name}', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      await _pump(tester, const Locale('en'));
      expect(find.text('Settings'), findsOneWidget);
      await _pick(tester, code);
      expect(_dir(tester, find.byKey(const ValueKey('settings_list'))), dir);
      expect(find.text(_text(code, 'settings.language')), findsWidgets);
      Navigator.of(
        tester.element(find.byKey(const ValueKey('settings_list'))),
      ).pop();
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('probe_text'))).data,
        _text(code, 'settings.title'),
      );
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('probe_rtl'))).data,
        dir == TextDirection.rtl ? 'rtl' : 'ltr',
      );
      final sp = await SharedPreferences.getInstance();
      expect(sp.getString('locale'), code);
    });
  }

  testWidgets('picker lists all six languages natively', (tester) async {
    await _pump(tester, const Locale('ar'));
    await tester.tap(find.byKey(const ValueKey('open_settings')));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.byKey(const ValueKey('settings_language_tile')),
      find.byKey(const ValueKey('settings_list')),
      const Offset(0, 300),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings_language_tile')));
    await tester.pumpAndSettle();
    for (final name in AppLanguages.nativeNames.values) {
      expect(find.text(name), findsWidgets, reason: name);
    }
  });

  testWidgets('a saved Persian locale is restored on the next start', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'locale': 'fa'});
    await tester.runAsync(EasyLocalization.ensureInitialized);
    await _pump(tester, const Locale('ar'));
    expect(currentLocale(tester).languageCode, 'fa');
    expect(
      _dir(tester, find.byKey(const ValueKey('probe_text'))),
      TextDirection.rtl,
    );
  });
}
