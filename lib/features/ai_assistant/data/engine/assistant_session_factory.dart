import 'package:genkit/genkit.dart';
import 'package:genkit_firebase_ai/genkit_firebase_ai.dart';

import '../../../../core/firebase/firebase_bootstrap.dart';
import '../../../../core/logging/safe_log.dart';
import '../../../../core/permissions/permission_service.dart';
import '../tools/ask_user_tool.dart';
import '../models/assistant_config.dart';
import 'clarification.dart';
import 'assistant_actions.dart';
import 'assistant_engine.dart';
import 'assistant_tool.dart';
import 'system_instruction.dart';
import 'tool_executor.dart';
import 'tool_registry.dart';
import 'genkit_assistant_engine.dart';
import '../tools/tool_support.dart';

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

  final List<AssistantModel>? _injected;
  final Object? _modelConfig;

  Genkit get _genkit => _ai ??= _createGenkit();

  Genkit _createGenkit() {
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

  AssistantSession create({
    required String Function() languageCode,
    AssistantActionPort? actions,
  }) {
    final principal = _principal();
    final tools = ToolRegistry.forPrincipal([
      ..._catalog().where((t) => actions != null || t is! AppActionTool),
      const AskUserTool(),
    ], principal);
    final clarifications = ClarificationTracker(
      maxClarifications: config.maxClarifications,
    );
    final executor = ToolExecutor(
      tools: tools,
      principal: _principal,
      config: config,
      languageCode: languageCode,
      clock: _clock,
      clarifications: clarifications,
      actions: actions,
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
          pendingRequest: clarifications.pending?.describe(
            maxClarifications: clarifications.maxClarifications,
          ),
          lastLookup: clarifications.lastCall?.describe(),
          imagesSupported: config.supportsMedia,
          actionsSupported: actions != null,
        );
      },
    );
    return AssistantSession(
      engine: engine,
      executor: executor,
      principal: principal,
    );
  }

  static AssistantPrincipal principalFrom(PermissionService p) =>
      AssistantPrincipal(
        isAuthenticated: p.isAuthenticated,
        isFullAccess: p.isFullAccess,
        canSeePrices: p.canSeePrices,
        allowedBranchIds: p.allowedBranchIds,
      );
}
