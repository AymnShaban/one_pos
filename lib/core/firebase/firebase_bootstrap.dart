import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';
import '../logging/safe_log.dart';

enum FirebaseBootstrapStatus {
  notStarted,
  ready,
  readyWithoutAppCheck,
  unsupportedPlatform,
  failed,
}

class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static FirebaseBootstrapStatus _status = FirebaseBootstrapStatus.notStarted;

  static FirebaseBootstrapStatus get status => _status;

  @visibleForTesting
  static set debugStatus(FirebaseBootstrapStatus s) => _status = s;

  static bool get isFirebaseReady =>
      _status == FirebaseBootstrapStatus.ready ||
      _status == FirebaseBootstrapStatus.readyWithoutAppCheck;

  static bool platformHasFirebase({
    bool isWeb = kIsWeb,
    TargetPlatform? platform,
  }) {
    if (isWeb) return true;

    switch (platform ?? defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return true;
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return false;
    }
  }

  static Future<FirebaseBootstrapStatus> init() async {
    if (!platformHasFirebase()) {
      _log('Unsupported platform');

      return _status = FirebaseBootstrapStatus.unsupportedPlatform;
    }

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      _log('Firebase initialized successfully');
    } catch (e, stackTrace) {
      _log('Firebase.initializeApp failed: ${_describe(e)}', stackTrace);

      return _status = FirebaseBootstrapStatus.failed;
    }

    try {
      _log('Activating App Check. Release mode: $kReleaseMode');

      await FirebaseAppCheck.instance.activate(
        providerAndroid: androidProvider(),
        providerApple: appleProvider(),
      );

      _log(
        'App Check activated successfully '
        '(${useDebugProvider ? 'debug' : 'production'} provider'
        '${useDebugProvider && _debugToken.isNotEmpty ? ', token from --dart-define' : ''})',
      );

      _status = FirebaseBootstrapStatus.ready;

      unawaited(appCheckTokenCheck = verifyAppCheckToken());

      return _status;
    } catch (e, stackTrace) {
      appCheckError = _describe(e);

      _log('App Check activation FAILED: $appCheckError', stackTrace);

      return _status = FirebaseBootstrapStatus.readyWithoutAppCheck;
    }
  }

  static const String _debugToken = String.fromEnvironment(
    'APP_CHECK_DEBUG_TOKEN',
  );

  static bool get useDebugProvider => !kReleaseMode;

  @visibleForTesting
  static AndroidAppCheckProvider androidProvider({bool? debug}) =>
      (debug ?? useDebugProvider)
      ? AndroidDebugProvider(
          debugToken: _debugToken.isEmpty ? null : _debugToken,
        )
      : const AndroidPlayIntegrityProvider();

  @visibleForTesting
  static AppleAppCheckProvider appleProvider({bool? debug}) =>
      (debug ?? useDebugProvider)
      ? AppleDebugProvider(debugToken: _debugToken.isEmpty ? null : _debugToken)
      : const AppleAppAttestWithDeviceCheckFallbackProvider();

  static String? appCheckError;

  static bool appCheckTokenOk = false;

  static AppCheckFailureCategory? appCheckFailureCategory;

  static Future<bool>? appCheckTokenCheck;

  static Future<bool> verifyAppCheckToken() async {
    _log('App Check token check started');

    try {
      final token = await FirebaseAppCheck.instance.getToken();

      appCheckTokenOk = token != null && token.isNotEmpty;
      appCheckError = appCheckTokenOk ? null : 'No token returned';
      appCheckFailureCategory = appCheckTokenOk
          ? null
          : AppCheckFailureCategory.noToken;

      _log(
        appCheckTokenOk
            ? 'App Check token OK'
            : 'App Check token FAILED: category=noToken',
      );
    } catch (e, stackTrace) {
      appCheckTokenOk = false;
      appCheckError = _describe(e);
      appCheckFailureCategory = categorizeAppCheckFailure(e);

      _log(
        'App Check token FAILED: category=${appCheckFailureCategory!.name} '
        '$appCheckError',
        stackTrace,
      );
    }

    return appCheckTokenOk;
  }

  static AppCheckFailureCategory categorizeAppCheckFailure(Object e) {
    final text = (e is FirebaseException ? '${e.code} ${e.message}' : '$e')
        .toLowerCase();
    if (text.contains('too many attempts')) {
      return AppCheckFailureCategory.throttled;
    }
    if (text.contains('integrity api error') ||
        text.contains('integrityserviceexception')) {
      return AppCheckFailureCategory.attestationProvider;
    }
    if (text.contains('app attestation failed') ||
        RegExp(r'code: ?4\d\d').hasMatch(text)) {
      return AppCheckFailureCategory.exchangeRejected;
    }
    if (isNetworkErrorText(text)) return AppCheckFailureCategory.network;
    return AppCheckFailureCategory.unknown;
  }

  static bool isNetworkErrorText(String text) {
    final t = text.toLowerCase();
    return t.contains('unknownhostexception') ||
        t.contains('unable to resolve host') ||
        t.contains('sockettimeoutexception') ||
        t.contains('connectexception') ||
        t.contains('network error') ||
        t.contains('network is unreachable') ||
        t.contains('failed host lookup') ||
        t.contains('timed out');
  }

  static String _describe(Object e) => e is FirebaseException
      ? '${e.plugin}/${e.code}: ${e.message ?? ''}'
      : '${e.runtimeType}: $e';

  static void _log(String message, [StackTrace? stackTrace]) =>
      SafeLog.info('firebase_bootstrap', message, stackTrace: stackTrace);
}

enum AppCheckFailureCategory {
  attestationProvider,

  exchangeRejected,

  throttled,

  network,

  noToken,

  unknown,
}
