part of 'genkit_assistant_engine.dart';

extension _EngineAttempt on GenkitAssistantEngine {
  Future<({AssistantFailureKind? failure, bool streamedText})> _attempt(
    AssistantModel model,
    String text,
    List<AssistantImage> images,
    StreamController<AssistantEvent> out,
    CancellationController cancel,
  ) async {
    _executor.startTurn();
    _executor.clarifications.beginAttempt();
    var streamed = false;
    final own = CancellationController();
    unawaited(cancel.token.whenCancelled.then((_) => own.cancel('user')));
    try {
      final stream = _ai.generateStream<dynamic, dynamic>(
        model: model.ref,
        system: _system(),
        messages: GenkitHistory.trimmed(_history, config.maxHistoryMessages),
        prompt: images.isEmpty ? text : null,
        promptParts: GenkitToolAdapter.promptParts(text, images),
        tools: _tools,
        maxTurns: config.maxModelTurns,
        config: _modelConfig,
        cancel: own.token,
      );
      final result = await GenkitTurnStream.pump(
        stream,
        out: out,
        cancel: own,
        onText: () => streamed = true,
        idleTimeout: config.modelIdleTimeout,
        paused: () => _executor.isBusy,
      );
      if (result == null || own.isCancelled) {
        return (failure: null, streamedText: streamed);
      }
      final failure = GenkitFailureMapper.fromResult(result, model.name);
      if (failure != null) return (failure: failure, streamedText: streamed);
      _history
        ..clear()
        ..addAll(
          GenkitHistory.withoutOldMedia(
            result.messages.where((m) => m.role != Role.system),
          ),
        );
      _executor.clarifications.commit();
      return (failure: null, streamedText: streamed);
    } on TimeoutException {
      GenkitFailureMapper.log(
        '[${model.name}] no model activity, turn aborted',
      );
      return (
        failure: AssistantFailureKind.modelUnavailable,
        streamedText: streamed,
      );
    } catch (e, st) {
      if (cancel.isCancelled) return (failure: null, streamedText: streamed);
      final d = AssistantErrorDiagnosis.diagnose(cause: e);
      GenkitFailureMapper.log(
        '[${model.name}] turn threw: ${d.summary} → ${d.kind.name}',
        stackTrace: st,
      );
      return (failure: d.kind, streamedText: streamed);
    }
  }
}
