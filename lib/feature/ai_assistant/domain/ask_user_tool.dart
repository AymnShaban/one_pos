import 'assistant_tool.dart';
import 'assistant_ui_result.dart';
import 'clarification.dart';

/// Built-in `ask_user` capability: the model calls it to ask the user ONE
/// short question (optionally with quick-reply choices) instead of guessing
/// a missing value. It has no endpoint and no side effect; [ToolExecutor]
/// handles it specially (no tool chip, no card) and emits an
/// [AssistantQuestion] the chat renders under the answer bubble.
///
/// Why a pseudo-tool and not genkit's interrupt: an interrupt leaves an
/// unanswered tool request in the history, which the next user message would
/// have to resume through a special path; a normal tool response keeps the
/// history valid for every model, retry and fallback.
class AskUserTool implements AssistantTool {
  const AskUserTool();

  static const String toolName = 'ask_user';

  /// Never ask for these (secrets) — ar / en / fr.
  static final RegExp _secret = RegExp(
    r'password|passcode|\bpin\b|\botp\b|token|api key|secret|cvv|card number|'
    r'كلمه السر|كلمة السر|كلمة المرور|كلمه المرور|الرقم السري|رمز التحقق|'
    r'mot de passe|code secret',
    caseSensitive: false,
  );

  @override
  String get name => toolName;

  @override
  String get description =>
      'Ask the user ONE short question when a REQUIRED value is missing, a '
      'value was invalid, or a name matched several records. Pass quick-reply '
      'choices when the answer is one of a known set (enum options, lookup '
      'candidates exactly as returned); use kind "period" for dates. After '
      'calling it, reply with only that question and stop. Never ask for '
      'something the user already said, for optional values that have a '
      'default, or for passwords / codes / any secret.';

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {
      'question': {
        'type': 'string',
        'description': "One short question in the user's language.",
        'minLength': 2,
        'maxLength': 300,
      },
      'kind': {
        'type': 'string',
        'description':
            'free_text (no options), choice (pass choices) or period (date chips).',
        'enum': ['free_text', 'choice', 'period'],
        'default': 'free_text',
      },
      'choices': {
        'type': 'array',
        'description': 'Up to 8 quick-reply options, exact labels.',
        'items': {'type': 'string', 'minLength': 1, 'maxLength': 80},
        'maxItems': 8,
      },
      'tool': {
        'type': 'string',
        'description': 'The tool you will call with the answer.',
        'maxLength': 60,
      },
      'parameters': {
        'type': 'array',
        'description': 'Names of the parameters you are asking for.',
        'items': {'type': 'string', 'maxLength': 40},
        'maxItems': 6,
      },
    },
    'required': ['question'],
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.authenticated;

  /// Rejects questions asking for secrets.
  static bool asksForSecret(String question) => _secret.hasMatch(question);

  /// Builds the question from VALIDATED arguments.
  static AssistantQuestion questionFrom(Map<String, Object?> args) {
    final choices = [
      for (final c in (args['choices'] as List?) ?? const [])
        if ('$c'.trim().isNotEmpty) QuickReply.text('$c'.trim()),
    ];
    final kind = switch (args['kind']) {
      'period' => QuestionKind.period,
      'choice' => choices.isEmpty ? QuestionKind.freeText : QuestionKind.choice,
      _ => choices.isEmpty ? QuestionKind.freeText : QuestionKind.choice,
    };
    return AssistantQuestion(
      text: '${args['question']}'.trim(),
      kind: kind,
      choices: kind == QuestionKind.choice ? choices : const [],
      toolName: args['tool'] as String?,
      parameters: [for (final p in (args['parameters'] as List?) ?? []) '$p'],
    );
  }

  /// Model-facing acknowledgement.
  static Map<String, Object?> shown() => {
    'ok': true,
    'status': 'question_shown',
    'instruction':
        'The question (and any choices) is now shown to the user. Reply with '
        "only that same short question in the user's language and stop: do "
        'not call any other tool in this turn and do not answer it yourself.',
  };

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext context,
  ) async => shown();

  @override
  AssistantUiResult? present(
    Map<String, Object?> result,
    ToolCallContext context,
  ) => null;
}
