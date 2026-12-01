import '../engine/assistant_actions.dart';
import '../engine/assistant_tool.dart';

class ActionOutcomes {
  const ActionOutcomes._();

  static void raise(ActionOutcome outcome) {
    switch (outcome) {
      case ActionOutcome.done:
        return;
      case ActionOutcome.cancelled:
        throw const ToolError(ToolErrorCode.cancelledByUser);
      case ActionOutcome.unavailable:
        throw const ToolError(ToolErrorCode.actionUnavailable);
      case ActionOutcome.failed:
        throw const ToolError(ToolErrorCode.server);
    }
  }
}
