import '../engine/assistant_tool.dart';
import '../models/assistant_ui_result.dart';
import 'company_knowledge.dart';

class CompanyInfoTool implements AssistantTool {
  const CompanyInfoTool();

  @override
  String get name => 'get_company_info';

  @override
  String get description =>
      'Official information about TheOne System (the company behind this '
      'app) taken from its website ${CompanyKnowledge.website}: company, '
      'contact (offices, phones, WhatsApp, emails), products (software per '
      'industry), support (channels, hours, training, free first year), '
      'pricing (no public price list) and policies (refunds). Use for any '
      'question about the company, its products, contact or support. Answer '
      'ONLY from the returned facts.';

  @override
  Map<String, Object?> get parametersSchema => {
    'type': 'object',
    'properties': {
      'topic': {
        'type': 'string',
        'enum': CompanyKnowledge.topicIds,
        'description': 'Which part of the company information is needed.',
      },
    },
    'required': ['topic'],
    'additionalProperties': false,
  };

  @override
  ToolAccess get access => ToolAccess.authenticated;

  @override
  Future<Map<String, Object?>> run(
    Map<String, Object?> args,
    ToolCallContext ctx,
  ) async {
    final topic = CompanyKnowledge.byId(args['topic'] as String?);
    if (topic == null) {
      throw const ToolError(
        ToolErrorCode.invalidArguments,
        parameter: 'topic',
        detail: 'unknown topic',
      );
    }
    return {
      'topic': topic.id,
      'source': 'website',
      'source_urls': topic.sources,
      'as_of': CompanyKnowledge.snapshotDate,
      'facts': topic.factsFor(ctx.languageCode),
      'note':
          'These facts come from the official website. Start the answer '
          'with "According to TheOne System website" (in the user\'s '
          'language). If the answer is not in the facts, say the website '
          'does not state it and suggest contacting the company. Never '
          'invent features, prices or policies.',
    };
  }

  @override
  AssistantUiResult? present(Map<String, Object?> r, ToolCallContext ctx) =>
      KnowledgeResult(
        titleKey: 'ai_assistant.card_company_info',
        facts: [for (final f in (r['facts'] as List? ?? const [])) '$f'],
        sources: [
          for (final s in (r['source_urls'] as List? ?? const [])) '$s',
        ],
      );
}
