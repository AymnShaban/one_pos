import 'dart:async';

import 'package:genkit/genkit.dart';

import 'assistant_engine.dart';

class GenkitTurnStream {
  const GenkitTurnStream._();

  static const Duration watchdogTick = Duration(seconds: 1);

  static Future<GenerateResult<dynamic>?> pump(
    ActionStream<GenerateResponseChunk<dynamic>, GenerateResult<dynamic>>
    stream, {
    required StreamController<AssistantEvent> out,
    required CancellationController cancel,
    required void Function() onText,
    Duration? idleTimeout,
    bool Function()? paused,
  }) async {
    final streamedDone = Completer<void>();
    final idle = Stopwatch()..start();
    var timedOut = false;
    final limit = idleTimeout;
    final watchdog = limit == null
        ? null
        : Timer.periodic(watchdogTick, (_) {
            if (paused?.call() ?? false) {
              idle.reset();
              return;
            }
            if (timedOut || idle.elapsed < limit) return;
            timedOut = true;
            cancel.cancel('model idle timeout');
          });
    final sub = stream.listen(
      (chunk) {
        idle.reset();
        if (cancel.isCancelled) return;
        if (chunk.role != null && chunk.role != Role.model) return;
        final t = chunk.text;
        if (t.isNotEmpty && !out.isClosed) {
          onText();
          out.add(AssistantTextDelta(t));
        }
      },
      onError: (Object e, StackTrace st) {
        if (!streamedDone.isCompleted) streamedDone.completeError(e, st);
      },
      onDone: () {
        if (!streamedDone.isCompleted) streamedDone.complete();
      },
      cancelOnError: true,
    );
    try {
      await Future.any([streamedDone.future, cancel.token.whenCancelled]);
      if (cancel.isCancelled) {
        unawaited(sub.cancel());
        if (timedOut) throw TimeoutException('model idle', limit);
        return null;
      }
      final result = await Future.any<GenerateResult<dynamic>?>([
        stream.onResult,
        cancel.token.whenCancelled.then((_) => null),
      ]);
      if (timedOut) throw TimeoutException('model idle', limit);
      return result;
    } catch (e) {
      if (timedOut && e is! TimeoutException) {
        throw TimeoutException('model idle', limit);
      }
      rethrow;
    } finally {
      watchdog?.cancel();
    }
  }
}
