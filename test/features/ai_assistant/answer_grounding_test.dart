import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/ai_assistant/data/engine/answer_grounding.dart';
import 'package:one_pos/features/ai_assistant/data/engine/assistant_engine.dart';
import 'package:one_pos/features/ai_assistant/data/engine/assistant_session_factory.dart';
import 'package:one_pos/features/ai_assistant/data/engine/assistant_tool.dart';
import 'package:one_pos/features/ai_assistant/data/models/assistant_config.dart';
import 'package:one_pos/features/ai_assistant/data/models/assistant_ui_result.dart';
import 'package:one_pos/features/ai_assistant/presentation/manager/assistant_llm_provider.dart';

import 'fakes.dart';

class _SalesTool implements AssistantTool {
  _SalesTool({this.fail = false});
  final bool fail;

  @override
  String get name => 'get_fixed_sales';
  @override
  String get description => 'fixed sales';
  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {},
    'additionalProperties': false,
  };
  @override
  ToolAccess get access => ToolAccess.authenticated;
  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> a,
    ToolCallContext c,
  ) async {
    if (fail) throw const ToolError(ToolErrorCode.network);
    return {'sales_text': '51,402.250 KWD', 'invoices': 37};
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext c) => null;
}

Future<AssistantMessageMeta> _turn(
  List<FakeStep> script, {
  bool fail = false,
}) async {
  final ai = testGenkit();
  final model = ScriptedModel(ai, script);
  final session = AssistantSessionFactory(
    catalog: () => [_SalesTool(fail: fail)],
    principal: () => fullAccess,
    ai: ai,
    model: model.ref,
    clock: () => fixedNow,
  ).create(languageCode: () => 'en');
  final p = AssistantLlmProvider(
    engine: session.engine,
    config: const AssistantConfig(),
    failureMessage: (k) => 'FAILED:${k.name}',
    clock: () => fixedNow,
  );
  await p
      .sendMessageStream('sales today?')
      .toList()
      .catchError((_) => <String>[]);
  return p.metaOf(p.history.last);
}

void main() {
  group('AnswerGrounding', () {
    final today = DateTime(2026, 11, 30);

    test('Arabic digits and thousands separators are normalised', () {
      expect(AnswerGrounding.numbersIn('المبيعات ٥١٬٤٠٢٫٢٥ د.ك'), ['51402.25']);
      expect(AnswerGrounding.numbersIn('51,402.250 KWD'), ['51402.250']);
    });

    test('figures from tool evidence are verified, invented ones are not', () {
      final bad = AnswerGrounding.unverified(
        answer: 'Sales were 51,402.250 KWD over 37 invoices, profit 9,999.',
        evidence: ['{"sales_text":"51,402.250 KWD","invoices":37}'],
        prompt: 'sales today?',
        today: today,
      );
      expect(bad, ['9999']);
    });

    test('rounding a real figure is allowed, a different figure is not', () {
      const ev = ['{"total":"8.073"}'];
      expect(
        AnswerGrounding.unverified(
          answer: '8.07',
          evidence: ev,
          prompt: '',
          today: today,
        ),
        isEmpty,
      );
      expect(
        AnswerGrounding.unverified(
          answer: '8.09',
          evidence: ev,
          prompt: '',
          today: today,
        ),
        ['8.09'],
      );
    });

    test('the user\'s own numbers, today\'s date and single digits pass', () {
      expect(
        AnswerGrounding.unverified(
          answer: 'Invoice 1234 on 30/11/2026, step 2',
          evidence: const [],
          prompt: 'show invoice 1234',
          today: today,
        ),
        isEmpty,
      );
    });

    test('an intro that promises data is detected', () {
      expect(AnswerGrounding.promisesData('إليك ملخص مبيعات اليوم:'), isTrue);
      expect(AnswerGrounding.promisesData('Sales are fine.'), isFalse);
    });
  });

  group('provider never presents unverified figures', () {
    test('numbers without any tool call become a clear failure', () async {
      final meta = await _turn([
        const FakeStep.text('Today sales were 12,500.000 KWD.'),
      ]);
      expect(meta.failure, AssistantFailureKind.ungrounded);
      expect(meta.retryable, isTrue);
    });

    test('an empty data promise without a tool call is a failure', () async {
      final meta = await _turn([
        const FakeStep.text("Here is today's sales summary:"),
      ]);
      expect(meta.failure, AssistantFailureKind.ungrounded);
    });

    test('a failed tool followed by invented numbers is a failure', () async {
      final meta = await _turn([
        const FakeStep.tools([('get_fixed_sales', {})]),
        const FakeStep.text('Sales were 12,500.000 KWD.'),
      ], fail: true);
      expect(meta.failure, AssistantFailureKind.ungrounded);
    });

    test('numbers that come from the tool are accepted', () async {
      final meta = await _turn([
        const FakeStep.tools([('get_fixed_sales', {})]),
        const FakeStep.text('Sales: 51,402.250 KWD from 37 invoices.'),
      ]);
      expect(meta.failure, isNull);
      expect(meta.unverified, isFalse);
      expect(meta.tools.any((t) => t.evidence != null), isTrue);
    });

    test('extra invented numbers next to real data are flagged', () async {
      final meta = await _turn([
        const FakeStep.tools([('get_fixed_sales', {})]),
        const FakeStep.text('Sales: 51,402.250 KWD, up 18.5% vs yesterday.'),
      ]);
      expect(meta.failure, isNull);
      expect(meta.unverified, isTrue);
    });

    test('plain how-to text is untouched', () async {
      final meta = await _turn([
        const FakeStep.text('Open the POS tab and tap a product.'),
      ]);
      expect(meta.failure, isNull);
      expect(meta.unverified, isFalse);
    });
  });
}
