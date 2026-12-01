import 'package:genkit/genkit.dart';

import '../../../../core/logging/safe_log.dart';
import 'assistant_engine.dart';
import 'assistant_error_diagnostics.dart';

class GenkitFailureMapper {
  const GenkitFailureMapper._();

  static AssistantFailureKind? mapFinish(
    FinishReason reason,
    String? status,
    String? message,
  ) {
    if (reason == FinishReason.failed) return mapStatus(status, message);
    if (reason == FinishReason.blocked) return AssistantFailureKind.blocked;
    if (reason == FinishReason.aborted) {
      return AssistantFailureKind.tooManySteps;
    }
    return null;
  }

  static AssistantFailureKind mapStatus(String? status, String? message) {
    final s = (status ?? '').toUpperCase().replaceAll('_', '');
    final m = (message ?? '').toLowerCase();
    if (s == 'RESOURCEEXHAUSTED' || m.contains('quota')) {
      return AssistantFailureKind.quota;
    }
    if (s == 'PERMISSIONDENIED' ||
        s == 'UNAUTHENTICATED' ||
        m.contains('app check') ||
        m.contains('appcheck') ||
        m.contains('api has not been used') ||
        m.contains('not enabled')) {
      return AssistantFailureKind.notAuthorized;
    }
    if (s == 'FAILEDPRECONDITION' && m.contains('block')) {
      return AssistantFailureKind.blocked;
    }
    if (s == 'UNAVAILABLE' || s == 'DEADLINEEXCEEDED') {
      if (m.contains('socket') ||
          m.contains('host lookup') ||
          m.contains('network')) {
        return AssistantFailureKind.offline;
      }
      return AssistantFailureKind.unavailable;
    }
    return AssistantFailureKind.unknown;
  }

  static bool isOverload(AssistantFailureKind k) =>
      k == AssistantFailureKind.quota || k == AssistantFailureKind.unavailable;

  static AssistantFailureKind? fromResult(
    GenerateResult<dynamic> result,
    String modelName,
  ) {
    final failure = mapFinish(
      result.finishReason,
      result.error?.status,
      result.error?.message,
    );
    if (failure == null) return null;
    if (result.finishReason != FinishReason.failed) {
      log('[$modelName] turn ended: ${result.finishReason} → ${failure.name}');
      return failure;
    }
    final d = AssistantErrorDiagnosis.diagnose(
      cause: result.cause,
      status: result.error?.status,
      message: result.error?.message,
    );
    log(
      '[$modelName] turn failed: ${d.summary} → ${d.kind.name}',
      stackTrace: stackOf(result.cause),
    );
    return d.kind;
  }

  static void log(String msg, {StackTrace? stackTrace}) =>
      SafeLog.info('ai_assistant.engine', msg, stackTrace: stackTrace);

  static StackTrace? stackOf(Object? cause) {
    Object? c = cause;
    StackTrace? st;
    for (var i = 0; i < 5 && c is GenkitException; i++) {
      st = c.stackTrace ?? st;
      c = c.cause;
    }
    return st;
  }
}
