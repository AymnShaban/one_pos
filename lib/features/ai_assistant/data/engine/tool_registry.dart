import 'assistant_tool.dart';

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

class ProposedAction {
  const ProposedAction({required this.kind, required this.details});

  final String kind;

  final Map<String, String> details;
}
