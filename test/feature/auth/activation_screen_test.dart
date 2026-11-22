import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:one_pos/feature/auth/bloc/activation_bloc/activation_bloc.dart';
import 'package:one_pos/feature/auth/data_source/auth_data_source.dart';
import 'package:one_pos/feature/auth/models/activation_model.dart';
import 'package:one_pos/feature/auth/presentation/screens/activation_screen.dart';
import 'package:one_pos/feature/auth/presentation/widgets/activation_help_section.dart';
import 'package:one_pos/feature/auth/presentation/widgets/activation_method_card.dart';
import 'package:one_pos/feature/auth/presentation/widgets/nfc_activation_sheet.dart';
import 'package:one_pos/core/http/either.dart';
import 'package:one_pos/core/http/failure.dart';
import 'package:one_pos/feature/main/support/presentation/screens/faq_screen.dart';
import 'package:one_pos/feature/main/support/presentation/screens/support_screen.dart';

/// Fake data source — records calls and returns canned results. No network.
class _FakeAuthDataSource implements AuthDataSource {
  int getDeviceConfigCalls = 0;
  List<String> lastKeys = const [];
  Duration delay = Duration.zero;
  Either<Failure, ActivationModel> Function() onGetDeviceConfig =
      () => Left(AuthFailure(message: 'auth.no_configuration_found'));

  @override
  Future<Either<Failure, ActivationModel>> getDeviceConfig({
    required String key1,
    required String key2,
    required String key3,
    required String key4,
    required String deviceCode,
    required String deviceWifiMAC,
    required String deviceModel,
    required String deviceName,
  }) async {
    getDeviceConfigCalls++;
    lastKeys = [key1, key2, key3, key4];
    if (delay > Duration.zero) await Future.delayed(delay);
    return onGetDeviceConfig();
  }

  @override
  Future<Either<Failure, void>> checkDeviceActivation({
    required String activationCode,
    required String deviceCode,
    required String deviceWifiMAC,
    required String deviceModel,
    required String deviceName,
  }) async =>
      const Right(null);

  @override
  Future<Either<Failure, void>> deactivateDevice({
    required String activationCode,
  }) async =>
      const Right(null);
}

/// Real bloc, but with device-plugin initialization disabled so widget tests
/// don't touch network_info_plus / device_info_plus platform channels.
/// This overrides only test-irrelevant setup — no business logic is changed.
class _TestActivationBloc extends ActivationBloc {
  _TestActivationBloc(AuthDataSource dataSource)
      : super(dataSource: dataSource);

  @override
  Future<void> initDevice(BuildContext context) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final binding = TestWidgetsFlutterBinding.instance;

  // Platform channels used indirectly by the screen's alternative methods.
  const permissionChannel =
      MethodChannel('flutter.baseflow.com/permissions/methods');
  const nfcChannel = MethodChannel('plugins.flutter.io/nfc_manager');

  bool cameraGranted = false;
  bool nfcAvailable = false;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  setUp(() {
    cameraGranted = false;
    nfcAvailable = false;

    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      permissionChannel,
      (call) async {
        switch (call.method) {
          case 'checkPermissionStatus':
            return cameraGranted ? 1 : 0; // granted : denied
          case 'requestPermissions':
            final requested = (call.arguments as List).cast<int>();
            return {for (final p in requested) p: cameraGranted ? 1 : 0};
          default:
            return null;
        }
      },
    );

    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      nfcChannel,
      (call) async {
        switch (call.method) {
          case 'Nfc#isAvailable':
            return nfcAvailable;
          case 'Nfc#startSession':
          case 'Nfc#stopSession':
            return null;
          default:
            return null;
        }
      },
    );
  });

  tearDown(() {
    binding.defaultBinaryMessenger
        .setMockMethodCallHandler(permissionChannel, null);
    binding.defaultBinaryMessenger
        .setMockMethodCallHandler(nfcChannel, null);
  });

  Future<ActivationBloc> pumpActivationScreen(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    _FakeAuthDataSource? dataSource,
    Size size = const Size(375, 812),
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final bloc = _TestActivationBloc(dataSource ?? _FakeAuthDataSource());

    final widget = EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
      path: 'assets/translation',
      fallbackLocale: const Locale('ar'),
      startLocale: locale,
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, _) => MaterialApp(
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          home: BlocProvider<ActivationBloc>.value(
            value: bloc,
            child: const ActivationScreen(),
          ),
        ),
      ),
    );

    // EasyLocalization loads its JSON via rootBundle (real async IO) which the
    // fake-async pumpAndSettle won't advance. runAsync lets that IO complete so
    // the localized screen is actually built before we assert on it.
    await tester.runAsync(() async {
      await tester.pumpWidget(widget);
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    return bloc;
  }

  // ===========================================================================
  // UI / layout
  // ===========================================================================
  group('Activation screen – UI & layout', () {
    testWidgets('renders without a layout exception', (tester) async {
      await pumpActivationScreen(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(ActivationScreen), findsOneWidget);
    });

    testWidgets('shows the four manual Active Code fields', (tester) async {
      await pumpActivationScreen(tester);
      expect(find.byType(TextFormField), findsNWidgets(4));
    });

    testWidgets('shows the Activate button', (tester) async {
      await pumpActivationScreen(tester);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('shows the Barcode and NFC options', (tester) async {
      await pumpActivationScreen(tester);
      expect(find.byType(ActivationMethodCard), findsNWidgets(2));
      expect(find.byIcon(Icons.qr_code_scanner_rounded), findsOneWidget);
      expect(find.byIcon(Icons.contactless_rounded), findsOneWidget);
      expect(find.text('Scan Barcode'), findsOneWidget);
      expect(find.text('NFC Activation'), findsOneWidget);
    });

    testWidgets('renders in English (LTR) without exception', (tester) async {
      await pumpActivationScreen(tester, locale: const Locale('en'));
      expect(tester.takeException(), isNull);
      expect(Directionality.of(tester.element(find.byType(ActivationScreen))),
          TextDirection.ltr);
    });

    testWidgets('renders in Arabic (RTL) without exception', (tester) async {
      await pumpActivationScreen(tester, locale: const Locale('ar'));
      expect(tester.takeException(), isNull);
      expect(Directionality.of(tester.element(find.byType(ActivationScreen))),
          TextDirection.rtl);
      expect(find.text('مسح الباركود'), findsOneWidget);
    });

    testWidgets('does not overflow on a small screen', (tester) async {
      await pumpActivationScreen(tester, size: const Size(320, 480));
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not overflow when the keyboard reduces height',
        (tester) async {
      // A short viewport simulates the space left above the keyboard.
      await pumpActivationScreen(tester, size: const Size(375, 360));
      expect(tester.takeException(), isNull);
    });
  });

  // ===========================================================================
  // Manual activation
  // ===========================================================================
  group('Activation screen – manual activation', () {
    testWidgets('empty code does not call the API', (tester) async {
      final ds = _FakeAuthDataSource();
      await pumpActivationScreen(tester, dataSource: ds);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(ds.getDeviceConfigCalls, 0);
    });

    testWidgets('valid code is submitted to the existing activation flow',
        (tester) async {
      final ds = _FakeAuthDataSource();
      await pumpActivationScreen(tester, dataSource: ds);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'ABCD');
      await tester.enterText(fields.at(1), 'EFGH');
      await tester.enterText(fields.at(2), 'IJKL');
      await tester.enterText(fields.at(3), 'MNOP');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(ds.getDeviceConfigCalls, 1);
      expect(ds.lastKeys, ['ABCD', 'EFGH', 'IJKL', 'MNOP']);
    });

    testWidgets('shows a loading spinner and blocks a second submit',
        (tester) async {
      final ds = _FakeAuthDataSource()..delay = const Duration(milliseconds: 400);
      await pumpActivationScreen(tester, dataSource: ds);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'ABCD');
      await tester.enterText(fields.at(1), 'EFGH');
      await tester.enterText(fields.at(2), 'IJKL');
      await tester.enterText(fields.at(3), 'MNOP');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump(); // enter loading state

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      // The button is replaced by the spinner, so it cannot be tapped again.
      expect(find.byType(ElevatedButton), findsNothing);

      await tester.pumpAndSettle();
      expect(ds.getDeviceConfigCalls, 1);
    });

    testWidgets('invalid/failed response is handled without crashing',
        (tester) async {
      final ds = _FakeAuthDataSource()
        ..onGetDeviceConfig =
            () => Left(AuthFailure(message: 'auth.no_configuration_found'));
      await pumpActivationScreen(tester, dataSource: ds);

      final fields = find.byType(TextFormField);
      for (var i = 0; i < 4; i++) {
        await tester.enterText(fields.at(i), 'KEY$i');
      }
      await tester.enterText(fields.at(0), 'KEYA'); // ensure length 4
      await tester.enterText(fields.at(1), 'KEYB');
      await tester.enterText(fields.at(2), 'KEYC');
      await tester.enterText(fields.at(3), 'KEYD');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(ds.getDeviceConfigCalls, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('network failure is handled gracefully', (tester) async {
      final ds = _FakeAuthDataSource()
        ..onGetDeviceConfig =
            () => Left(NetworkFailure(message: 'common.error'));
      await pumpActivationScreen(tester, dataSource: ds);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'ABCD');
      await tester.enterText(fields.at(1), 'EFGH');
      await tester.enterText(fields.at(2), 'IJKL');
      await tester.enterText(fields.at(3), 'MNOP');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(ds.getDeviceConfigCalls, 1);
      expect(tester.takeException(), isNull);
    });
  });

  // ===========================================================================
  // Extracted code (barcode / NFC) reaches the existing activation flow
  // ===========================================================================
  group('Activation screen – extracted code reaches the flow', () {
    testWidgets('a captured code populates the fields and submits unchanged',
        (tester) async {
      final ds = _FakeAuthDataSource();
      final bloc = await pumpActivationScreen(tester, dataSource: ds);

      // Barcode & NFC both feed the manual fields via pasteFullCode.
      bloc.pasteFullCode('7283-9D98-F38D-43SA');
      await tester.pump();
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(ds.getDeviceConfigCalls, 1);
      expect(ds.lastKeys, ['7283', '9D98', 'F38D', '43SA']);
    });
  });

  // ===========================================================================
  // Barcode
  // ===========================================================================
  group('Activation screen – barcode', () {
    testWidgets('tapping Barcode requests camera permission; denial is safe',
        (tester) async {
      cameraGranted = false;
      await pumpActivationScreen(tester);

      await tester.tap(find.byType(ActivationMethodCard).at(0));
      await tester.pumpAndSettle();

      // Denied permission must not crash and must not open the scanner view.
      expect(tester.takeException(), isNull);
      expect(find.byType(ActivationScreen), findsOneWidget);
    });
  });

  // ===========================================================================
  // NFC
  // ===========================================================================
  group('Activation screen – NFC', () {
    testWidgets('tapping NFC opens the NFC sheet', (tester) async {
      nfcAvailable = true;
      await pumpActivationScreen(tester);

      await tester.tap(find.byType(ActivationMethodCard).at(1));
      await tester.pumpAndSettle();

      expect(find.byType(NfcActivationSheet), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows an unavailable message on unsupported/disabled NFC',
        (tester) async {
      nfcAvailable = false;
      await pumpActivationScreen(tester);

      await tester.tap(find.byType(ActivationMethodCard).at(1));
      await tester.pumpAndSettle();

      expect(
        find.text(
            'NFC is not available. Make sure your device supports NFC and it is enabled.'),
        findsOneWidget,
      );
    });

    testWidgets('cancelling the NFC sheet cleans up without error',
        (tester) async {
      nfcAvailable = true;
      await pumpActivationScreen(tester);

      await tester.tap(find.byType(ActivationMethodCard).at(1));
      await tester.pumpAndSettle();
      expect(find.byType(NfcActivationSheet), findsOneWidget);

      // Cancel button inside the sheet dismisses it and stops the reader.
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();

      expect(find.byType(NfcActivationSheet), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  // ===========================================================================
  // Help & Support (reachable before activation)
  // ===========================================================================
  group('Activation screen – Help & Support', () {
    const supportBtn = ValueKey('activation_help_support_button');
    const faqBtn = ValueKey('activation_help_faq_button');

    Future<void> tapVisible(WidgetTester tester, Key key) async {
      await tester.ensureVisible(find.byKey(key));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
    }

    testWidgets('shows the Need help section in English', (tester) async {
      await pumpActivationScreen(tester);
      expect(find.byType(ActivationHelpSection), findsOneWidget);
      expect(find.text('Need help?'), findsOneWidget);
      expect(find.text('Support & Contact'), findsOneWidget);
      expect(find.text('FAQ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows the Need help section in Arabic (RTL)', (tester) async {
      await pumpActivationScreen(tester, locale: const Locale('ar'));
      expect(find.text('هل تحتاج إلى مساعدة؟'), findsOneWidget);
      expect(find.text('الدعم والتواصل'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('opens the existing Support screen and returns to Activation',
        (tester) async {
      final ds = _FakeAuthDataSource();
      await pumpActivationScreen(tester, dataSource: ds);

      await tapVisible(tester, supportBtn);
      expect(find.byType(SupportScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Back via the screen's own header back button.
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded).first);
      await tester.pumpAndSettle();
      expect(find.byType(SupportScreen), findsNothing);
      expect(find.byType(ActivationScreen), findsOneWidget);
      expect(ds.getDeviceConfigCalls, 0); // no activation/API call
    });

    testWidgets('opens the existing FAQ screen and returns to Activation',
        (tester) async {
      await pumpActivationScreen(tester);

      await tapVisible(tester, faqBtn);
      expect(find.byType(FaqScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded).first);
      await tester.pumpAndSettle();
      expect(find.byType(FaqScreen), findsNothing);
      expect(find.byType(ActivationScreen), findsOneWidget);
    });
  });
}
