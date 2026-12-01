import 'package:flutter/foundation.dart';
import 'dart:ui' show ErrorCallback;
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/errors/error_reporting.dart';

class _Capture implements CrashReporter {
  final reports = <ErrorReport>[];
  @override
  Future<void> record(ErrorReport report) async => reports.add(report);
}

class _Broken implements CrashReporter {
  @override
  Future<void> record(ErrorReport report) => throw StateError('reporter down');
}

void main() {
  late FlutterExceptionHandler? savedFlutter;
  late ErrorCallback? savedPlatform;

  setUp(() {
    savedFlutter = FlutterError.onError;
    savedPlatform = PlatformDispatcher.instance.onError;
    ErrorReporting.resetForTest();
  });
  tearDown(() {
    FlutterError.onError = savedFlutter;
    PlatformDispatcher.instance.onError = savedPlatform;
    ErrorReporting.resetForTest();
  });

  test('secrets and personal data never reach a reporter', () {
    const jwt =
        'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.abcdefghijklmnopqrstu';
    final text = ErrorReporting.sanitize(
      Exception(
        'login failed for ali@example.com phone +966 55 123 4567 '
        'token=abc123secret Bearer $jwt password=hunter2',
      ),
    );
    expect(text, isNot(contains('ali@example.com')));
    expect(text, isNot(contains('123 4567')));
    expect(text, isNot(contains('abc123secret')));
    expect(text, isNot(contains(jwt)));
    expect(text, contains('login failed'));
  });

  test('framework errors are reported once and the default handler still '
      'runs (not swallowed)', () async {
    var previousCalled = 0;
    FlutterError.onError = (_) => previousCalled++;
    final cap = _Capture();
    ErrorReporting.install(reporters: [cap]);

    FlutterError.onError!(
      FlutterErrorDetails(
        exception: RangeError('index 5'),
        stack: StackTrace.current,
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(cap.reports.single.type, 'RangeError');
    expect(cap.reports.single.source, 'flutter');
    expect(cap.reports.single.fatal, isTrue);
    expect(previousCalled, 1);
  });

  test('uncaught async errors are reported and handled', () async {
    final cap = _Capture();
    ErrorReporting.install(reporters: [cap]);
    final handled = PlatformDispatcher.instance.onError!(
      StateError('boom'),
      StackTrace.current,
    );
    await Future<void>.delayed(Duration.zero);
    expect(handled, isTrue);
    expect(cap.reports.single.source, 'platform');
    expect(cap.reports.single.fatal, isFalse);
  });

  test('a failing reporter never breaks the others or the app', () async {
    final cap = _Capture();
    ErrorReporting.install(reporters: [_Broken(), cap]);
    ErrorReporting.report(Exception('x'), null);
    await Future<void>.delayed(Duration.zero);
    expect(cap.reports, hasLength(1));
  });

  test('install is idempotent; later calls only add reporters', () async {
    final a = _Capture();
    final b = _Capture();
    ErrorReporting.install(reporters: [a]);
    ErrorReporting.install(reporters: [a, b]);
    expect(ErrorReporting.reporters, [a, b]);
    ErrorReporting.report(Exception('y'), null);
    await Future<void>.delayed(Duration.zero);
    expect(a.reports, hasLength(1));
    expect(b.reports, hasLength(1));
  });
}
