import 'assistant_tool.dart';

/// Builds the tool set for ONE principal: tools the user may not use are
/// never registered (the model doesn't even see them), and [ToolExecutor]
/// re-checks access at execution time (defense in depth).
class ToolRegistry {
  const ToolRegistry._();

  static Map<String, AssistantTool> forPrincipal(
    Iterable<AssistantTool> catalog,
    AssistantPrincipal principal,
  ) {
    final out = <String, AssistantTool>{};
    for (final t in catalog) {
      if (!principal.allows(t.access)) continue;
      if (out.containsKey(t.name)) {
        throw StateError('Duplicate assistant tool name: ${t.name}');
      }
      out[t.name] = t;
    }
    return out;
  }
}

// ───────────────────────────────────────────────────────────────────────────
// EXTENSION POINT (v2, NOT ENABLED): "propose then confirm" write actions.
//
// v1 registers READ-ONLY tools only. A future write capability must follow
// this pattern and must never execute from the model's call directly:
//
//   1. The model calls a `propose_<action>` tool. Its handler validates the
//      arguments and returns a ProposedAction (kind + exact human-readable
//      details), WITHOUT side effects — e.g. via genkit's
//      `ToolResult.interrupt(proposal)`, which pauses the generation loop.
//   2. The chat UI shows a confirmation dialog with those exact details.
//   3. Only the user's explicit tap runs the action through the app's normal
//      datasource/bloc path (same validation, permissions, error handling as
//      the screen that owns it); the result is then sent back to the model
//      (genkit `interruptRespond`).
//
// Nothing implements ProposedAction yet, and ToolRegistry never registers a
// tool whose access would allow writes.
// ───────────────────────────────────────────────────────────────────────────

/// v2 placeholder: an action the model proposes and the user must confirm.
class ProposedAction {
  const ProposedAction({required this.kind, required this.details});

  /// Stable action id, e.g. `create_receipt_voucher`.
  final String kind;

  /// Exact, localized key/value details shown in the confirmation dialog.
  final Map<String, String> details;
}
