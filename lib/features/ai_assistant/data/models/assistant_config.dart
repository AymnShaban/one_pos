import 'assistant_media.dart';

class AssistantConfig {
  const AssistantConfig({
    this.modelName = defaultModelName,
    this.maxToolCallsPerTurn = 5,
    this.maxClarifications = 2,
    this.maxModelTurns = 6,
    this.toolTimeout = const Duration(seconds: 20),
    this.modelIdleTimeout = const Duration(seconds: 45),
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

  final AssistantMediaPolicy media;

  bool get supportsMedia =>
      modelChain.every((m) => m.startsWith('gemini-') && !m.contains('-tts'));

  static const List<String> defaultFallbackModelNames = [
    'gemini-3.5-flash-lite',
    'gemini-3.1-flash-lite',
  ];

  final List<String> fallbackModelNames;

  List<String> get modelChain => {modelName, ...fallbackModelNames}.toList();

  final int overloadRetries;
  final Duration retryBackoff;

  final int circuitBreakerThreshold;
  final Duration circuitBreakerCooldown;

  static const String defaultModelName = 'gemini-3.6-flash';

  final String modelName;

  final int maxToolCallsPerTurn;

  final int maxClarifications;

  final int maxModelTurns;

  final Duration toolTimeout;

  final Duration modelIdleTimeout;

  final int toolRetries;

  final int maxRows;

  final int maxInputChars;

  final int maxOutputTokens;

  final Duration minIntervalBetweenMessages;

  final int maxHistoryMessages;
}
