import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter_ai_toolkit/flutter_ai_toolkit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:genkit/genkit.dart';
import 'package:one_pos/core/firebase/firebase_bootstrap.dart';
import 'package:one_pos/core/logging/safe_log.dart';
import 'package:one_pos/feature/ai_assistant/data/assistant_error_diagnostics.dart';
import 'package:one_pos/feature/ai_assistant/data/assistant_session_factory.dart';
import 'package:one_pos/feature/ai_assistant/domain/assistant_config.dart';
import 'package:one_pos/feature/ai_assistant/domain/assistant_engine.dart';
import 'package:one_pos/feature/ai_assistant/presentation/assistant_llm_provider.dart';
import 'package:one_pos/feature/ai_assistant/presentation/screens/ai_assistant_screen.dart';

import 'fakes.dart';

/// The exact exception firebase_ai 3.15.0 lets escape from
/// `FirebaseAppCheck.getToken()` when the debug token is not registered.
FirebaseException appCheckFailure() => FirebaseException(
  plugin: 'firebase_app_check',
  code: 'unknown',
  message:
      'Error returned from API. code: 403 body: App attestation failed. '
      'Failed to exchange debug token.',
);

/// A model whose call throws like firebase_ai does before any HTTP request.
AssistantSessionFactory throwingFactory(Object error) {
  final ai = testGenkit();
  ai.defineModel(name: 'throwing', fn: (req, ctx) async => throw error);
  return AssistantSessionFactory(
    catalog: () => fakeCatalog(),
    principal: () => fullAccess,
    ai: ai,
    model: modelRef('throwing'),
    clock: () => fixedNow,
  );
}

void main() {
  group('Error diagnosis (unwraps the INTERNAL fallback)', () {
    test('App Check FirebaseException wrapped as INTERNAL → appCheck', () {
      final wrapped = GenkitException(
        appCheckFailure().message!,
        status: StatusCode.internal,
        cause: appCheckFailure(),
      );
      final d = AssistantErrorDiagnosis.diagnose(
        cause: wrapped,
        status: 'INTERNAL',
        message: wrapped.message,
      );
      expect(d.kind, AssistantFailureKind.appCheck);
      expect(d.summary, contains('status=INTERNAL'));
      expect(
        d.summary,
        contains('FirebaseException(firebase_app_check/unknown)'),
      );
      expect(d.summary, contains('http=403'));
    });

    test('404 / NOT_FOUND model → modelUnavailable', () {
      final d = AssistantErrorDiagnosis.diagnose(
        cause: GenkitException(
          'models/gemini-x is not found for API version v1beta',
          status: StatusCode.notFound,
        ),
        status: 'NOT_FOUND',
      );
      expect(d.kind, AssistantFailureKind.modelUnavailable);
    });

    test('API not enabled → notAuthorized', () {
      final d = AssistantErrorDiagnosis.diagnose(
        cause: GenkitException(
          'Firebase AI Logic API has not been used in project 991923128551',
          status: StatusCode.permissionDenied,
        ),
        status: 'PERMISSION_DENIED',
      );
      expect(d.kind, AssistantFailureKind.notAuthorized);
    });

    test('quota / unavailable / offline / unknown', () {
      expect(
        AssistantErrorDiagnosis.diagnose(
          cause: null,
          status: 'RESOURCE_EXHAUSTED',
        ).kind,
        AssistantFailureKind.quota,
      );
      expect(
        AssistantErrorDiagnosis.diagnose(
          cause: null,
          status: 'UNAVAILABLE',
          message: 'overloaded',
        ).kind,
        AssistantFailureKind.unavailable,
      );
      expect(
        AssistantErrorDiagnosis.diagnose(
          cause: null,
          status: 'UNAVAILABLE',
          message: 'SocketException: Failed host lookup',
        ).kind,
        AssistantFailureKind.offline,
      );
      expect(
        AssistantErrorDiagnosis.diagnose(
          cause: StateError('x'),
          status: 'INTERNAL',
        ).kind,
        AssistantFailureKind.unknown,
      );
    });

    test('summary never contains keys or tokens', () {
      final d = AssistantErrorDiagnosis.diagnose(
        cause: GenkitException(
          'bad request key=AIzaSyD0Xq7Yq40vSu1M4HQ5alFonaFdRS token=eyJhbGciOi.secret',
          status: StatusCode.invalidArgument,
        ),
      );
      expect(d.summary, isNot(contains('AIzaSyD0Xq7')));
      expect(d.summary, isNot(contains('eyJhbGciOi')));
      expect(d.summary, contains('<redacted>'));
    });
  });

  group('Engine: real failure path', () {
    test(
      'model call throwing the App Check FirebaseException → appCheck (not unknown)',
      () async {
        final s = throwingFactory(
          appCheckFailure(),
        ).create(languageCode: () => 'ar');
        final events = await s.engine.send('مبيعات اليوم').toList();
        expect(
          events.whereType<AssistantFailed>().single.kind,
          AssistantFailureKind.appCheck,
        );
      },
    );

    test('a 404 from the model call → modelUnavailable', () async {
      final s = throwingFactory(
        GenkitException('model not found', status: StatusCode.notFound),
      ).create(languageCode: () => 'en');
      final events = await s.engine.send('hi').toList();
      expect(
        events.whereType<AssistantFailed>().single.kind,
        AssistantFailureKind.modelUnavailable,
      );
    });

    test('provider shows the Arabic App Check message in the bubble', () async {
      final s = throwingFactory(
        appCheckFailure(),
      ).create(languageCode: () => 'ar');
      final p = AssistantLlmProvider(
        engine: s.engine,
        config: const AssistantConfig(),
        failureMessage: (k) => AiAssistantScreen.failureKey(k),
      );
      await expectLater(
        p.sendMessageStream('مرحبا').toList(),
        throwsA(isA<LlmFailureException>()),
      );
      expect(p.history.last.text, 'ai_assistant.error_app_check');
      expect(p.lastFailure, AssistantFailureKind.appCheck);
    });

    test('several messages in one conversation keep history', () async {
      final ai = testGenkit();
      final model = ScriptedModel(ai, const [
        FakeStep.text('one'),
        FakeStep.text('two'),
        FakeStep.text('three'),
      ]);
      final s = AssistantSessionFactory(
        catalog: () => fakeCatalog(),
        principal: () => fullAccess,
        ai: ai,
        model: model.ref,
        clock: () => fixedNow,
      ).create(languageCode: () => 'ar');
      for (final q in ['أ', 'ب', 'ج']) {
        final ev = await s.engine.send(q).toList();
        expect(ev.whereType<AssistantFailed>(), isEmpty);
      }
      expect(
        model.requests.last.messages.where((m) => m.role == Role.user).length,
        3,
      );
      expect(
        model.requests.last.messages.where((m) => m.role == Role.model).length,
        2,
      );
    });
  });

  group('App Check providers', () {
    test('debug/profile builds → debug providers (no hardcoded token)', () {
      final a = FirebaseBootstrap.androidProvider(debug: true);
      final i = FirebaseBootstrap.appleProvider(debug: true);
      expect(a, isA<AndroidDebugProvider>());
      expect(i, isA<AppleDebugProvider>());
      // Without --dart-define the native SDK generates the token.
      expect((a as AndroidDebugProvider).debugToken, isNull);
      expect((i as AppleDebugProvider).debugToken, isNull);
    });

    test('release builds → Play Integrity / App Attest (+DeviceCheck)', () {
      expect(
        FirebaseBootstrap.androidProvider(debug: false),
        isA<AndroidPlayIntegrityProvider>(),
      );
      expect(
        FirebaseBootstrap.appleProvider(debug: false),
        isA<AppleAppAttestWithDeviceCheckFallbackProvider>(),
      );
    });

    test('tests run as non-release → debug provider is the default', () {
      expect(FirebaseBootstrap.useDebugProvider, isTrue);
    });
  });

  test('every failure kind has a localized key', () {
    for (final k in AssistantFailureKind.values) {
      expect(
        AiAssistantScreen.failureKey(k),
        startsWith('ai_assistant.error_'),
      );
    }
  });

  group('App Check failure categories (Release diagnostics)', () {
    FirebaseException appCheck(String message) => FirebaseException(
      plugin: 'firebase_app_check',
      code: 'unknown',
      message: message,
    );

    test('exact Release/emulator failure → exchangeRejected → appCheck', () {
      // Captured from Logcat on the emulator (Release APK, Play Integrity).
      final e = appCheck(
        'Error returned from API. code: 403 body: App attestation failed.',
      );
      expect(
        FirebaseBootstrap.categorizeAppCheckFailure(e),
        AppCheckFailureCategory.exchangeRejected,
      );
      final d = AssistantErrorDiagnosis.diagnose(
        cause: GenkitException(
          e.message!,
          status: StatusCode.internal,
          cause: e,
        ),
      );
      expect(d.kind, AssistantFailureKind.appCheck);
      expect(d.summary, contains('appCheck=exchangeRejected'));
    });

    test('Play Integrity API error → attestationProvider', () {
      expect(
        FirebaseBootstrap.categorizeAppCheckFailure(
          appCheck('-9: Integrity API error (-9): Binding to the service failed.'),
        ),
        AppCheckFailureCategory.attestationProvider,
      );
    });

    test('throttled → throttled', () {
      expect(
        FirebaseBootstrap.categorizeAppCheckFailure(
          appCheck('Too many attempts.'),
        ),
        AppCheckFailureCategory.throttled,
      );
    });

    test('offline App Check failure is reported as offline, not appCheck', () {
      final e = appCheck(
        'java.net.UnknownHostException: Unable to resolve host '
        '"firebaseappcheck.googleapis.com"',
      );
      expect(
        FirebaseBootstrap.categorizeAppCheckFailure(e),
        AppCheckFailureCategory.network,
      );
      final d = AssistantErrorDiagnosis.diagnose(
        cause: GenkitException('$e', status: StatusCode.internal, cause: e),
      );
      expect(d.kind, AssistantFailureKind.offline);
    });

    test('unrelated 403 is not reported as an App Check failure', () {
      final d = AssistantErrorDiagnosis.diagnose(
        cause: GenkitException(
          'Requests from this Android client application '
          'com.TheOneSystem.TheOneAppPos are blocked.',
          status: StatusCode.permissionDenied,
        ),
        status: 'PERMISSION_DENIED',
      );
      expect(d.kind, AssistantFailureKind.notAuthorized);
    });
  });

  group('SafeLog redaction', () {
    test('redacts tokens, keys and JWT-like strings', () {
      final jwt = '${'a' * 50}.${'b' * 60}.${'c' * 45}';
      final out = SafeLog.redact(
        'key=AIzaSyA1234567890abcdef token=$jwt Bearer xyz.abc $jwt',
      );
      expect(out, isNot(contains('AIzaSy')));
      expect(out, isNot(contains('a' * 50)));
      expect(out, isNot(contains('b' * 60)));
      expect(out, isNot(contains('xyz.abc')));
      expect(out, contains('<redacted>'));
    });

    test('keeps plugin/code/category text readable', () {
      const msg =
          'App Check token FAILED: category=exchangeRejected '
          'firebase_app_check/unknown: Error returned from API. code: 403';
      expect(SafeLog.redact(msg), msg);
    });
  });
}
