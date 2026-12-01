part of 'assistant_ui_result.dart';

enum ActionKind { navigation, print, session }

class ActionResult extends AssistantUiResult {
  const ActionResult({
    required super.titleKey,
    super.titleArgs,
    required this.kind,
    this.detailKey,
    this.detail,
  });

  final ActionKind kind;

  final String? detailKey;

  final String? detail;

  @override
  Map<String, Object?> toJson() => {
    'type': 'action',
    'title': titleKey,
    'kind': kind.name,
    if (detailKey != null) 'detail_key': detailKey,
    if (detail != null) 'detail': detail,
  };
}

class KnowledgeResult extends AssistantUiResult {
  const KnowledgeResult({
    required super.titleKey,
    super.titleArgs,
    required this.facts,
    required this.sources,
  });

  final List<String> facts;

  final List<String> sources;

  @override
  Map<String, Object?> toJson() => {
    'type': 'knowledge',
    'title': titleKey,
    'facts': facts,
    'sources': sources,
  };
}
