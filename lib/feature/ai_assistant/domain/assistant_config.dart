import 'assistant_media.dart';

/// THE single place for the AI assistant's tunables: model, backend and the
/// per-turn safety / cost limits. Change the model here (or wire it to Remote
/// Config later — see docs/AI_ASSISTANT_REPORT.md).
class AssistantConfig {
  const AssistantConfig({
    this.modelName = defaultModelName,
    this.maxToolCallsPerTurn = 5,
    this.maxClarifications = 2,
    this.maxModelTurns = 6,
    this.toolTimeout = const Duration(seconds: 20),
    this.toolRetries = 1,
    this.maxRows = 20,
    this.maxInputChars = 800,
    this.maxOutputTokens = 1024,
    this.minIntervalBetweenMessages = const Duration(seconds: 2),
    this.maxHistoryMessages = 24,
    this.fallbackModelNames = defaultFallbackModelNames,
    this.overloadRetries = 1,
    this.retryBackoff = const Duration(milliseconds: 800),
    this.circuitBreakerThreshold = 3,
    this.circuitBreakerCooldown = const Duration(seconds: 60),
    this.media = const AssistantMediaPolicy(),
  });

  /// Image / voice-note limits.
  final AssistantMediaPolicy media;

  /// Whether EVERY model of the chain accepts image / audio input, using the
  /// same rule as genkit_firebase_ai 1.0.0 (`known_models.dart`
  /// `ModelFamily.of`: `gemini-*` text / image / live models advertise
  /// `media: true`; `-tts` and non-Gemini models do not). If a fallback
  /// could not read images, the feature is off rather than pretended.
  bool get supportsMedia => modelChain.every(
    (m) => m.startsWith('gemini-') && !m.contains('-tts'),
  );

  /// Tried in order when the primary is overloaded / unavailable (stable,
  /// non-preview names; both serve the Gemini Developer API — verified in
  /// genkit_firebase_ai 1.0.0 `known_models.dart`).
  static const List<String> defaultFallbackModelNames = [
    'gemini-3.5-flash-lite',
    'gemini-3.1-flash-lite',
  ];

  /// Fallbacks after [modelName], in order.
  final List<String> fallbackModelNames;

  /// Primary model first, then fallbacks (duplicates removed).
  List<String> get modelChain => {modelName, ...fallbackModelNames}.toList();

  /// Extra attempts on the SAME model for overload errors (503 / 429),
  /// with exponential [retryBackoff] (800 ms, 1.6 s, …).
  final int overloadRetries;
  final Duration retryBackoff;

  /// After this many consecutive overload failures a model is skipped for
  /// [circuitBreakerCooldown] (goes straight to the next model).
  final int circuitBreakerThreshold;
  final Duration circuitBreakerCooldown;

  /// Primary Gemini model served through Firebase AI Logic (Gemini Developer
  /// API). In genkit_firebase_ai 1.0.0's known-models list as a Developer-API
  /// model (`lib/src/known_models.dart`: gemini36Flash, backend developerApi).
  static const String defaultModelName = 'gemini-3.6-flash';

  final String modelName;

  /// Hard cap on tool executions for ONE user message (enforced by the
  /// executor; the model gets a `too_many_tool_calls` error object after it).
  final int maxToolCallsPerTurn;

  /// Invalid answers to one question before the assistant stops asking and
  /// offers to cancel.
  final int maxClarifications;

  /// Genkit `maxTurns` (model ⇄ tool round trips) for one user message.
  final int maxModelTurns;

  /// Per tool call timeout (each attempt).
  final Duration toolTimeout;

  /// Extra attempts for transient (network/timeout) tool failures.
  final int toolRetries;

  /// Max rows any list-returning tool may hand to the model.
  final int maxRows;

  /// Max characters of one user message (longer input is rejected).
  final int maxInputChars;

  /// Cap on generated tokens per model call.
  final int maxOutputTokens;

  /// Client-side rate limit between two user messages.
  final Duration minIntervalBetweenMessages;

  /// Older turns beyond this are dropped from the context sent to the model.
  final int maxHistoryMessages;
}
