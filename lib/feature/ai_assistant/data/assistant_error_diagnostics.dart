import 'package:firebase_ai/firebase_ai.dart' as fai;
import 'package:firebase_core/firebase_core.dart';
import 'package:genkit/genkit.dart';

import '../../../core/firebase/firebase_bootstrap.dart';
import '../domain/assistant_engine.dart';

/// Turns a failed generation into (a) the user-facing failure kind and (b) a
/// safe, debug-only diagnostic line.
///
/// Why this exists: genkit_firebase_ai maps any exception it does not
/// recognise to `INTERNAL` (`src/error_mapping.dart` fallback). The most
/// common such case is App Check: firebase_ai 3.15.0 calls
/// `FirebaseAppCheck.getToken()` WITHOUT a try/catch while building request
/// headers (`base_model.dart` `firebaseTokens`), so an unregistered debug token
/// throws a `FirebaseException` before any HTTP request is sent — which then
/// surfaces as "failed INTERNAL". The real reason is only in the cause chain,
/// so we unwrap it here instead of guessing from the status.
///
/// Never includes tokens, API keys, headers or message contents.
class AssistantErrorDiagnosis {
  const AssistantErrorDiagnosis(this.kind, this.summary);

  final AssistantFailureKind kind;

  /// e.g. `status=INTERNAL cause=FirebaseException(firebase_app_check/unknown)
  /// http=? message="Error returned from API. code: 403 …"`.
  final String summary;

  static AssistantErrorDiagnosis diagnose({
    required Object? cause,
    String? status,
    String? message,
  }) {
    final chain = <Object>[];
    Object? c = cause;
    while (c != null && chain.length < 5) {
      chain.add(c);
      c = c is GenkitException ? c.cause : null;
    }
    final genkit = chain.whereType<GenkitException>().firstOrNull;
    final root = chain.isEmpty ? null : chain.last;
    final effectiveStatus =
        status ?? genkit?.status.name ?? StatusCode.unknown.name;
    final details = genkit?.details;
    final http = _httpStatus(details) ?? _httpStatus(message);

    final summary = StringBuffer('status=$effectiveStatus');
    if (root is FirebaseException) {
      summary.write(' cause=FirebaseException(${root.plugin}/${root.code})');
      if (root.plugin == 'firebase_app_check') {
        summary.write(
          ' appCheck=${FirebaseBootstrap.categorizeAppCheckFailure(root).name}',
        );
      }
    } else if (root != null) {
      summary.write(' cause=${root.runtimeType}');
    }
    summary.write(' http=${http ?? '?'}');
    final rootMessage = switch (root) {
      FirebaseException(:final message) => message,
      fai.FirebaseAIException(:final message) => message,
      GenkitException(:final message) => message,
      _ => message,
    };
    if (rootMessage != null && rootMessage.isNotEmpty) {
      summary.write(' message="${_safe(rootMessage)}"');
    }

    return AssistantErrorDiagnosis(
      _kind(root, effectiveStatus, http, [message, rootMessage, details]),
      summary.toString(),
    );
  }

  static AssistantFailureKind _kind(
    Object? root,
    String status,
    int? http,
    List<String?> texts,
  ) {
    final text = texts.whereType<String>().join(' ').toLowerCase();
    final s = status.toUpperCase().replaceAll('_', '');

    // getToken() failed only because the device is offline: that is a
    // connectivity problem, not a failed device verification.
    if (root is FirebaseException &&
        root.plugin == 'firebase_app_check' &&
        FirebaseBootstrap.categorizeAppCheckFailure(root) ==
            AppCheckFailureCategory.network) {
      return AssistantFailureKind.offline;
    }
    // App Check could not produce a token (unregistered debug token, Play
    // Integrity not configured, attestation failed…) or the server rejected
    // the token.
    if ((root is FirebaseException && root.plugin == 'firebase_app_check') ||
        text.contains('app check') ||
        text.contains('appcheck') ||
        text.contains('app attestation') ||
        text.contains('debug token')) {
      return AssistantFailureKind.appCheck;
    }
    if (root is fai.ServiceApiNotEnabled ||
        text.contains('api has not been used') ||
        text.contains('is disabled') ||
        text.contains('not been enabled')) {
      return AssistantFailureKind.notAuthorized;
    }
    if (root is fai.QuotaExceeded || s == 'RESOURCEEXHAUSTED' || http == 429) {
      return AssistantFailureKind.quota;
    }
    // Unknown / retired model name for this backend or project.
    if (s == 'NOTFOUND' ||
        http == 404 ||
        (text.contains('model') &&
            (text.contains('not found') || text.contains('not supported')))) {
      return AssistantFailureKind.modelUnavailable;
    }
    if (s == 'PERMISSIONDENIED' ||
        s == 'UNAUTHENTICATED' ||
        http == 401 ||
        http == 403) {
      return AssistantFailureKind.notAuthorized;
    }
    if (s == 'FAILEDPRECONDITION' && text.contains('block')) {
      return AssistantFailureKind.blocked;
    }
    if (s == 'UNAVAILABLE' || s == 'DEADLINEEXCEEDED') {
      if (text.contains('socket') ||
          text.contains('host lookup') ||
          text.contains('network is unreachable') ||
          text.contains('connection')) {
        return AssistantFailureKind.offline;
      }
      return AssistantFailureKind.unavailable;
    }
    return AssistantFailureKind.unknown;
  }

  static int? _httpStatus(String? s) {
    if (s == null) return null;
    final m = RegExp(r'(?:code[:"\s]+|\b)(4\d\d|5\d\d)\b').firstMatch(s);
    return m == null ? null : int.tryParse(m.group(1)!);
  }

  /// Bounded and with anything token/key-like redacted.
  static String _safe(String s) {
    var out = s.replaceAll(RegExp(r'\s+'), ' ');
    out = out.replaceAllMapped(
      RegExp(r'(key=|token=|Bearer |AIza)[A-Za-z0-9_\-\.]+'),
      (m) => '${m[1]}<redacted>',
    );
    return out.length > 240 ? '${out.substring(0, 240)}…' : out;
  }
}
