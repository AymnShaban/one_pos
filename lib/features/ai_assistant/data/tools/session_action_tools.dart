import '../engine/assistant_actions.dart';
import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'action_outcomes.dart';

abstract class _SessionActionTool
    implements AssistantTool, ConfirmableTool, AppActionTool {
  const _SessionActionTool();

  SensitiveActionRequest get request;

  String get doneKey;

  @override
  Map<String, Object?> get parametersSchema => const {
    'type': 'object',
    'properties': {},
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.authenticated;

  @override
  SensitiveActionRequest confirmationFor(Map<String, Object?> args) => request;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final outcome = await ctx.requireActions.perform(request.kind);
    ActionOutcomes.raise(outcome);
    return {
      'done': request.kind.name,
      'note':
          'The user confirmed and the action is complete. Say so in one '
          'short line.',
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) =>
      ActionResult(titleKey: doneKey, kind: ActionKind.session);
}

class LogoutTool extends _SessionActionTool {
  const LogoutTool();

  @override
  String get name => 'logout';

  @override
  String get description =>
      'Signs the user out of the app. ONLY when the user explicitly asks to '
      'log out / sign out ("سجل خروج"). The app itself shows a confirmation '
      'dialog; never claim it is done unless this tool returns ok.';

  @override
  SensitiveActionRequest get request => SensitiveActionRequest.logout;

  @override
  String get doneKey => 'ai_assistant.action.logged_out';
}

class DeactivateDeviceTool extends _SessionActionTool {
  const DeactivateDeviceTool();

  @override
  String get name => 'deactivate_device';

  @override
  String get description =>
      'Deactivates this device\'s activation on the server (Settings ▸ '
      'reset activation / إلغاء تفعيل النسخة). ONLY when the user explicitly '
      'asks to deactivate or cancel the activation. The app shows a '
      'confirmation dialog explaining the consequences; never claim it is '
      'done unless this tool returns ok.';

  @override
  SensitiveActionRequest get request => SensitiveActionRequest.deactivateDevice;

  @override
  String get doneKey => 'ai_assistant.action.deactivated';
}
