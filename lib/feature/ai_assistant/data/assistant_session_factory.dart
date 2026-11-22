
import 'package:genkit/genkit.dart';
import 'package:genkit_firebase_ai/genkit_firebase_ai.dart';

import '../../../core/firebase/firebase_bootstrap.dart';
import '../../../core/logging/safe_log.dart';
import '../../../core/permissions/permission_service.dart';
import '../domain/ask_user_tool.dart';
import '../domain/assistant_config.dart';
import '../domain/clarification.dart';
import '../domain/assistant_engine.dart';
import '../domain/assistant_tool.dart';
import '../domain/system_instruction.dart';
import '../domain/tool_executor.dart';
import '../domain/tool_registry.dart';
import 'genkit_assistant_engine.dart';
import 'tools/tool_support.dart';

/// One chat session: engine + the executor built for the current user.
class AssistantSession {
  const AssistantSession({
    required this.engine,
    required this.executor,
    required this.principal,
  });

  final AssistantEngine engine;
  final ToolExecutor executor;
  final AssistantPrincipal principal;

  Iterable<String> get toolNames => executor.toolNames;
}

/// Builds sessions. Production uses Firebase AI Logic through
/// genkit_firebase_ai (Gemini Developer API backend, App Check read from the
/// default FirebaseApp); tests inject a [Genkit] with a fake model.
class AssistantSessionFactory {
  AssistantSessionFactory({
    required List<AssistantTool> Function() catalog,
    required AssistantPrincipal Function() principal,
    this.config = const AssistantConfig(),
    Genkit? ai,
    ModelRef? model,
    List<AssistantModel>? models,
    Object? modelConfig,
    DateTime Function()? clock,
  }) : _catalog = catalog,
       _principal = principal,
       _ai = ai,
       _injected =
           models ?? (model == null ? null : [(name: 'injected', ref: model)]),
       _modelConfig = modelConfig,
       _clock = clock ?? DateTime.now;

  final List<AssistantTool> Function() _catalog;
  final AssistantPrincipal Function() _principal;
  final AssistantConfig config;
  final DateTime Function() _clock;
  Genkit? _ai;

  /// Test-injected model chain (null → [AssistantConfig.modelChain]).
  final List<AssistantModel>? _injected;
  final Object? _modelConfig;

  /// Lazily created so nothing touches Firebase until the assistant opens.
  Genkit get _genkit => _ai ??= _createGenkit();

  Genkit _createGenkit() {
    // Release-visible; no tokens/keys (SafeLog also redacts).
    SafeLog.info(
      'ai_assistant.engine',
      'init: backend=Gemini Developer API (FirebaseAiProvider.googleAI) '
      'models=${config.modelChain.join(' → ')} '
      'firebase=${FirebaseBootstrap.status.name} '
      'appCheckTokenOk=${FirebaseBootstrap.appCheckTokenOk}'
      '${FirebaseBootstrap.appCheckFailureCategory == null ? '' : ' appCheckCategory=${FirebaseBootstrap.appCheckFailureCategory!.name}'}'
      '${FirebaseBootstrap.appCheckError == null ? '' : ' appCheckError="${FirebaseBootstrap.appCheckError}"'}',
    );
    return Genkit(plugins: [firebaseAI()], isDevEnv: false, promptDir: null);
  }

  /// Primary + fallbacks, each served by Firebase AI Logic.
  List<AssistantModel> get _models =>
      _injected ??
      [
        for (final name in config.modelChain)
          (name: name, ref: firebaseAI.gemini(name)),
      ];

  Object? get _config => _injected != null
      ? _modelConfig
      : (_modelConfig ??
            GeminiOptions(maxOutputTokens: config.maxOutputTokens));

  /// [languageCode] is read on every turn so the answer language follows the
  /// app language.
  AssistantSession create({required String Function() languageCode}) {
    final principal = _principal();
    // ask_user is built in: the model asks instead of guessing.
    final tools = ToolRegistry.forPrincipal([
      ..._catalog(),
      const AskUserTool(),
    ], principal);
    final clarifications = ClarificationTracker(
      maxClarifications: config.maxClarifications,
    );
    final executor = ToolExecutor(
      tools: tools,
      principal: _principal, // re-read at execution time
      config: config,
      languageCode: languageCode,
      clock: _clock,
      clarifications: clarifications,
    );
    final engine = GenkitAssistantEngine(
      ai: _genkit,
      models: _models,
      clock: _clock,
      executor: executor,
      config: config,
      modelConfig: _config,
      systemInstruction: () {
        final p = _principal();
        return AssistantSystemInstruction.build(
          languageCode: languageCode(),
          toolNames: executor.toolNames,
          today: ToolSupport.ymd(_clock()),
          canSeePrices: p.allows(ToolAccess.prices),
          isFullAccess: p.isFullAccess,
          // Re-sent on every attempt, so retries / fallback models / trimmed
          // history never lose the pending question.
          pendingRequest: clarifications.pending?.describe(
            maxClarifications: clarifications.maxClarifications,
          ),
          lastLookup: clarifications.lastCall?.describe(),
          imagesSupported: config.supportsMedia,
        );
      },
    );
    return AssistantSession(
      engine: engine,
      executor: executor,
      principal: principal,
    );
  }

  /// Maps the app's verified permission snapshot to the assistant principal.
  static AssistantPrincipal principalFrom(PermissionService p) =>
      AssistantPrincipal(
        isAuthenticated: p.isAuthenticated,
        isFullAccess: p.isFullAccess,
        canSeePrices: p.canSeePrices,
        allowedBranchIds: p.allowedBranchIds,
      );
}
