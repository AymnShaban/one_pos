import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/ai_assistant/data/engine/assistant_engine.dart';
import 'package:one_pos/features/ai_assistant/data/engine/assistant_session_factory.dart';
import 'package:one_pos/features/ai_assistant/data/engine/genkit_assistant_engine.dart';
import 'package:one_pos/features/ai_assistant/data/models/assistant_config.dart';

import 'fakes.dart';

AssistantSession _session({required List<bool> hangs, required Duration idle}) {
  final ai = testGenkit();
  final models = <AssistantModel>[
    for (var i = 0; i < hangs.length; i++)
      (
        name: 'm$i',
        ref: ScriptedModel(
          ai,
          [FakeStep.text('answer from m$i')],
          name: 'fake-m$i',
          hang: hangs[i],
        ).ref,
      ),
  ];
  return AssistantSessionFactory(
    catalog: fakeCatalog,
    principal: () => fullAccess,
    config: AssistantConfig(modelIdleTimeout: idle, overloadRetries: 0),
    ai: ai,
    models: models,
    clock: () => fixedNow,
  ).create(languageCode: () => 'en');
}

String _text(List<AssistantEvent> e) =>
    e.whereType<AssistantTextDelta>().map((d) => d.text).join();

void main() {
  test('a model that never answers ends the turn with a retryable '
      'failure instead of spinning forever', () async {
    final s = _session(hangs: [true], idle: const Duration(seconds: 2));
    final sw = Stopwatch()..start();
    final events = await s.engine
        .send('sales today')
        .toList()
        .timeout(const Duration(seconds: 20));
    final failed = events.whereType<AssistantFailed>().toList();
    expect(failed, hasLength(1));
    expect(failed.single.kind, AssistantFailureKind.modelUnavailable);
    expect(sw.elapsed, lessThan(const Duration(seconds: 10)));
  });

  test('a stalled primary model falls back to the next model', () async {
    final s = _session(hangs: [true, false], idle: const Duration(seconds: 2));
    final events = await s.engine
        .send('sales today')
        .toList()
        .timeout(const Duration(seconds: 20));
    expect(events.whereType<AssistantFailed>(), isEmpty);
    expect(_text(events).trim(), 'answer from m1');
    expect(events.whereType<AssistantAnsweredBy>().single.model, 'm1');
  });

  test('a normal answer is not affected by the watchdog', () async {
    final s = _session(hangs: [false], idle: const Duration(seconds: 2));
    final events = await s.engine.send('hi').toList();
    expect(events.whereType<AssistantFailed>(), isEmpty);
    expect(_text(events).trim(), 'answer from m0');
  });

  test('the engine is usable again after a timed-out turn', () async {
    final s = _session(hangs: [true], idle: const Duration(seconds: 1));
    await s.engine.send('first').toList().timeout(const Duration(seconds: 20));
    final events = await s.engine
        .send('second')
        .toList()
        .timeout(const Duration(seconds: 20));
    final kinds = events.whereType<AssistantFailed>().map((e) => e.kind);
    expect(kinds, isNot(contains(AssistantFailureKind.rateLimited)));
    expect(kinds, [AssistantFailureKind.modelUnavailable]);
  });

  test('Stop still cancels silently while a model is stalled', () async {
    final s = _session(hangs: [true], idle: const Duration(seconds: 30));
    final events = <AssistantEvent>[];
    final done = Completer<void>();
    s.engine.send('slow').listen(events.add, onDone: done.complete);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    s.engine.cancel();
    await done.future.timeout(const Duration(seconds: 5));
    expect(events.whereType<AssistantFailed>(), isEmpty);
  });
}
