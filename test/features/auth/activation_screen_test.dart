import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:one_pos/features/auth/presentation/manager/activation_bloc/activation_bloc.dart';
import 'package:one_pos/features/auth/data/datasources/auth_data_source.dart';
import 'package:one_pos/features/auth/data/models/activation_model.dart';
import 'package:one_pos/features/auth/presentation/screens/activation_screen.dart';
import 'package:one_pos/features/auth/presentation/widgets/activation_help_section.dart';
import 'package:one_pos/features/auth/presentation/widgets/activation_method_card.dart';
import 'package:one_pos/features/auth/presentation/widgets/nfc_activation_sheet.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/features/support/presentation/screens/faq_screen.dart';
import 'package:one_pos/features/support/presentation/screens/support_screen.dart';
import '../../helpers/pump_app.dart' show pumpUntilReady;

class _FakeAuthDataSource implements AuthDataSource {
  int getDeviceConfigCalls = 0;
  List<String> lastKeys = const [];
  Duration delay = Duration.zero;
  Either<Failure, ActivationModel> Function() onGetDeviceConfig = () =>
      Left(AuthFailure(message: 'auth.no_configuration_found'));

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
  }) async => const Right(null);

  @override
  Future<Either<Failure, void>> deactivateDevice({
    required String activationCode,
  }) async => const Right(null);
}

class _TestActivationBloc extends ActivationBloc {
  _TestActivationBloc(AuthDataSource dataSource)
    : super(dataSource: dataSource);

  @override
  Future<void> initDevice(BuildContext context) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final binding = TestWidgetsFlutterBinding.instance;

  const permissionChannel = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );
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

    binding.defaultBinaryMessenger.setMockMethodCallHandler(permissionChannel, (
      call,
    ) async {
      switch (call.method) {
        case 'checkPermissionStatus':
          return cameraGranted ? 1 : 0;
        case 'requestPermissions':
          final requested = (call.arguments as List).cast<int>();
          return {for (final p in requested) p: cameraGranted ? 1 : 0};
        default:
          return null;
      }
    });

    binding.defaultBinaryMessenger.setMockMethodCallHandler(nfcChannel, (
      call,
    ) async {
      switch (call.method) {
        case 'Nfc#isAvailable':
          return nfcAvailable;
        case 'Nfc#startSession':
        case 'Nfc#stopSession':
          return null;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      permissionChannel,
      null,
    );
    binding.defaultBinaryMessenger.setMockMethodCallHandler(nfcChannel, null);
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

    await tester.runAsync(() => tester.pumpWidget(widget));
    await pumpUntilReady(
      tester,
      () => find.byType(ActivationScreen).evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();
    return bloc;
  }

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
      expect(
        Directionality.of(tester.element(find.byType(ActivationScreen))),
        TextDirection.ltr,
      );
    });

    testWidgets('renders in Arabic (RTL) without exception', (tester) async {
      await pumpActivationScreen(tester, locale: const Locale('ar'));
      expect(tester.takeException(), isNull);
      expect(
        Directionality.of(tester.element(find.byType(ActivationScreen))),
        TextDirection.rtl,
      );
      expect(find.text('مسح الباركود'), findsOneWidget);
    });

    testWidgets('does not overflow on a small screen', (tester) async {
      await pumpActivationScreen(tester, size: const Size(320, 480));
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not overflow when the keyboard reduces height', (
      tester,
    ) async {
      await pumpActivationScreen(tester, size: const Size(375, 360));
      expect(tester.takeException(), isNull);
    });
  });

  group('Activation screen – manual activation', () {
    testWidgets('empty code does not call the API', (tester) async {
      final ds = _FakeAuthDataSource();
      await pumpActivationScreen(tester, dataSource: ds);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(ds.getDeviceConfigCalls, 0);
    });

    testWidgets('valid code is submitted to the existing activation flow', (
      tester,
    ) async {
      final ds = _FakeAuthDataSource();
      await pumpActivationScreen(tester, dataSource: ds);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'ABCD');
      await tester.enterText(fields.at(1), 'EFGH');
      await tester.enterText(fields.at(2), 'IJKL');
      await tester.enterText(fields.at(3), 'MNOP');
      await tester.pump();
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(ds.getDeviceConfigCalls, 1);
      expect(ds.lastKeys, ['ABCD', 'EFGH', 'IJKL', 'MNOP']);
    });

    testWidgets('shows a loading spinner and blocks a second submit', (
      tester,
    ) async {
      final ds = _FakeAuthDataSource()
        ..delay = const Duration(milliseconds: 400);
      await pumpActivationScreen(tester, dataSource: ds);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'ABCD');
      await tester.enterText(fields.at(1), 'EFGH');
      await tester.enterText(fields.at(2), 'IJKL');
      await tester.enterText(fields.at(3), 'MNOP');
      await tester.pump();
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(ElevatedButton), findsNothing);

      await tester.pumpAndSettle();
      expect(ds.getDeviceConfigCalls, 1);
    });

    testWidgets('invalid/failed response is handled without crashing', (
      tester,
    ) async {
      final ds = _FakeAuthDataSource()
        ..onGetDeviceConfig = () =>
            Left(AuthFailure(message: 'auth.no_configuration_found'));
      await pumpActivationScreen(tester, dataSource: ds);

      final fields = find.byType(TextFormField);
      for (var i = 0; i < 4; i++) {
        await tester.enterText(fields.at(i), 'KEY$i');
      }
      await tester.enterText(fields.at(0), 'KEYA');
      await tester.enterText(fields.at(1), 'KEYB');
      await tester.enterText(fields.at(2), 'KEYC');
      await tester.enterText(fields.at(3), 'KEYD');
      await tester.pump();
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(ds.getDeviceConfigCalls, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('network failure is handled gracefully', (tester) async {
      final ds = _FakeAuthDataSource()
        ..onGetDeviceConfig = () =>
            Left(NetworkFailure(message: 'common.error'));
      await pumpActivationScreen(tester, dataSource: ds);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'ABCD');
      await tester.enterText(fields.at(1), 'EFGH');
      await tester.enterText(fields.at(2), 'IJKL');
      await tester.enterText(fields.at(3), 'MNOP');
      await tester.pump();
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(ds.getDeviceConfigCalls, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('Activation screen – extracted code reaches the flow', () {
    testWidgets('a captured code populates the fields and submits unchanged', (
      tester,
    ) async {
      final ds = _FakeAuthDataSource();
      final bloc = await pumpActivationScreen(tester, dataSource: ds);

      bloc.pasteFullCode('7283-9D98-F38D-43SA');
      await tester.pump();
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(ds.getDeviceConfigCalls, 1);
      expect(ds.lastKeys, ['7283', '9D98', 'F38D', '43SA']);
    });
  });

  group('Activation screen – barcode', () {
    testWidgets('tapping Barcode requests camera permission; denial is safe', (
      tester,
    ) async {
      cameraGranted = false;
      await pumpActivationScreen(tester);

      await tester.ensureVisible(find.byType(ActivationMethodCard).at(0));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ActivationMethodCard).at(0));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ActivationScreen), findsOneWidget);
    });
  });

  group('Activation screen – NFC', () {
    testWidgets('tapping NFC opens the NFC sheet', (tester) async {
      nfcAvailable = true;
      await pumpActivationScreen(tester);

      await tester.ensureVisible(find.byType(ActivationMethodCard).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ActivationMethodCard).at(1));
      await tester.pumpAndSettle();

      expect(find.byType(NfcActivationSheet), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows an unavailable message on unsupported/disabled NFC', (
      tester,
    ) async {
      nfcAvailable = false;
      await pumpActivationScreen(tester);

      await tester.ensureVisible(find.byType(ActivationMethodCard).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ActivationMethodCard).at(1));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'NFC is not available. Make sure your device supports NFC and it is enabled.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('cancelling the NFC sheet cleans up without error', (
      tester,
    ) async {
      nfcAvailable = true;
      await pumpActivationScreen(tester);

      await tester.ensureVisible(find.byType(ActivationMethodCard).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ActivationMethodCard).at(1));
      await tester.pumpAndSettle();
      expect(find.byType(NfcActivationSheet), findsOneWidget);

      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();

      expect(find.byType(NfcActivationSheet), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('Activation screen – Help & Support', () {
    const supportBtn = ValueKey('activation_help_support_button');
    const faqBtn = ValueKey('activation_help_faq_button');

    Future<void> tapVisible(WidgetTester tester, Key key) async {
      await tester.ensureVisible(find.byKey(key));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
    }

    testWidgets('shows the Support section in English', (tester) async {
      await pumpActivationScreen(tester);
      expect(find.byType(ActivationHelpSection), findsOneWidget);
      expect(find.text('Have a question?'), findsOneWidget);
      expect(find.text('Contact Support'), findsOneWidget);
      expect(find.text('Frequently Asked Questions'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows the Support section in Arabic (RTL)', (tester) async {
      await pumpActivationScreen(tester, locale: const Locale('ar'));
      expect(find.text('هل لديك استفسار؟'), findsOneWidget);
      expect(find.text('تواصل مع الدعم الفني'), findsOneWidget);
      expect(find.text('الأسئلة الشائعة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('opens the existing Support screen and returns to Activation', (
      tester,
    ) async {
      final ds = _FakeAuthDataSource();
      await pumpActivationScreen(tester, dataSource: ds);

      await tapVisible(tester, supportBtn);
      expect(find.byType(SupportScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded).first);
      await tester.pumpAndSettle();
      expect(find.byType(SupportScreen), findsNothing);
      expect(find.byType(ActivationScreen), findsOneWidget);
      expect(ds.getDeviceConfigCalls, 0);
    });

    testWidgets('opens the existing FAQ screen and returns to Activation', (
      tester,
    ) async {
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

  group('Activation screen – backend error & structure', () {
    Future<void> submitCode(WidgetTester tester) async {
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'ABCD');
      await tester.enterText(fields.at(1), 'EFGH');
      await tester.enterText(fields.at(2), 'IJKL');
      await tester.enterText(fields.at(3), 'MNOP');
      await tester.pump();
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
    }

    _FakeAuthDataSource alreadyActivated() =>
        _FakeAuthDataSource()
          ..onGetDeviceConfig = () =>
              Left(ServerFailure(message: deviceAlreadyActivatedKey));

    testWidgets('"Device already activated" is shown in English', (
      tester,
    ) async {
      await pumpActivationScreen(tester, dataSource: alreadyActivated());
      await submitCode(tester);
      expect(find.text('This device is already activated.'), findsOneWidget);
      expect(find.text('auth.activation_server_error'), findsNothing);
    });

    testWidgets('"Device already activated" is shown in Arabic', (
      tester,
    ) async {
      await pumpActivationScreen(
        tester,
        locale: const Locale('ar'),
        dataSource: alreadyActivated(),
      );
      await submitCode(tester);
      expect(find.text('هذا الجهاز مُفعّل بالفعل.'), findsOneWidget);
    });

    testWidgets('the error clears once the code is edited', (tester) async {
      await pumpActivationScreen(tester, dataSource: alreadyActivated());
      await submitCode(tester);
      expect(find.text('This device is already activated.'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(3), 'MNOQ');
      await tester.pump();
      expect(find.text('This device is already activated.'), findsNothing);
    });

    testWidgets('a second submit while loading sends nothing', (tester) async {
      final ds = _FakeAuthDataSource()
        ..delay = const Duration(milliseconds: 300);
      final bloc = await pumpActivationScreen(tester, dataSource: ds);
      bloc.pasteFullCode('ABCD-EFGH-IJKL-MNOP');
      await tester.pump();

      expect(bloc.submitCurrentCode(), isTrue);
      await tester.pump();
      expect(bloc.submitCurrentCode(), isFalse);
      await tester.pumpAndSettle();
      expect(ds.getDeviceConfigCalls, 1);
    });

    test('ActivationScreen is a StatelessWidget', () {
      expect(const ActivationScreen(), isA<StatelessWidget>());
    });
  });
}
