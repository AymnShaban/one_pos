import 'package:genkit/genkit.dart';
import 'package:schemantic/schemantic.dart';

import '../models/assistant_media.dart';
import '../models/tool_parameters.dart';
import 'assistant_tool.dart';
import 'tool_executor.dart';

class GenkitToolAdapter {
  const GenkitToolAdapter._();

  static Tool from(AssistantTool t, ToolExecutor executor) {
    return Tool<Map<String, dynamic>, Map<String, dynamic>>(
      name: t.name,
      description: t.description + ToolParamCatalog.describe(t.name),
      inputSchema: SchemanticType.from<Map<String, dynamic>>(
        jsonSchema: ToolParamCatalog.augmentSchema(t.name, t.parametersSchema),
        parse: (json) =>
            json is Map ? Map<String, dynamic>.from(json) : <String, dynamic>{},
      ),
      fn: (input, ctx) async {
        final result = await executor.execute(t.name, input);
        return ToolResult.response(Map<String, dynamic>.from(result));
      },
    );
  }

  static List<Part>? promptParts(String text, List<AssistantImage> images) {
    if (images.isEmpty) return null;
    return [
      if (text.isNotEmpty) TextPart(text: text),
      ...images.map(
        (img) => MediaPart(
          media: Media(url: img.dataUrl, contentType: img.mimeType),
        ),
      ),
    ];
  }
}
