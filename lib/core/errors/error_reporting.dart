import 'dart:async';

import 'package:flutter/foundation.dart';

import '../logging/safe_log.dart';

abstract interface class CrashReporter {
  Future<void> record(ErrorReport report);
}

@immutable
class ErrorReport {
  const ErrorReport({
    required this.type,
    required this.message,
    required this.stack,
    required this.fatal,
    required this.source,
  });

  final String type;

  final String message;

  final StackTrace? stack;

  final bool fatal;

  final String source;
}

class LogCrashReporter implements CrashReporter {
  const LogCrashReporter();

  @override
  Future<void> record(ErrorReport r) async {
    SafeLog.info(
      'Error',
      '${r.fatal ? 'FATAL ' : ''}[${r.source}] ${r.type}: ${r.message}',
      stackTrace: r.stack,
    );
  }
}

abstract final class ErrorReporting {
  static final List<CrashReporter> _reporters = [];
  static bool _installed = false;

  static List<CrashReporter> get reporters => List.unmodifiable(_reporters);

  static void install({List<CrashReporter> reporters = const []}) {
    for (final r in reporters) {
      if (!_reporters.contains(r)) _reporters.add(r);
    }
    if (_installed) return;
    _installed = true;

    final previous = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      report(
        details.exception,
        details.stack,
        fatal: !details.silent,
        source: 'flutter',
      );
      if (previous != null) {
        previous(details);
      } else {
        FlutterError.presentError(details);
      }
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      report(error, stack, fatal: false, source: 'platform');
      return true;
    };
  }

  static void report(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
    String source = 'app',
  }) {
    final report = ErrorReport(
      type: error.runtimeType.toString(),
      message: sanitize(error),
      stack: stack,
      fatal: fatal,
      source: source,
    );
    for (final r in List.of(_reporters)) {
      unawaited(Future.sync(() => r.record(report)).catchError((Object _) {}));
    }
  }

  static final RegExp _email = RegExp(r'[\w.+-]+@[\w-]+\.[\w.-]+');

  static final RegExp _digits = RegExp(r'\+?\d[\d \-]{5,}\d');

  static String sanitize(Object error) {
    String text;
    try {
      text = error.toString();
    } catch (_) {
      text = '<unprintable ${error.runtimeType}>';
    }
    text = text.replaceAll(_email, '<email>').replaceAll(_digits, '<number>');
    return SafeLog.redact(text);
  }

  @visibleForTesting
  static void resetForTest() {
    _reporters.clear();
    _installed = false;
  }
}
