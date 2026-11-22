import 'assistant_ui_result.dart';

/// Fallback card for any tool without its own mapper (or whose mapper
/// failed): scalar fields become a key/value [StatsResult]; if there is a
/// list of maps, it becomes a [TableResult] of its scalar columns. Field
/// names are used as labels through `ai_assistant.field.<name>` keys, which
/// the widgets fall back to a humanized name for when no translation exists.
class GenericResultMapper {
  const GenericResultMapper._();

  static const int maxRows = 10;
  static const int maxColumns = 4;

  static AssistantUiResult map(String toolName, Map<String, Object?> result) {
    final titleKey = 'ai_assistant.tool.$toolName.done';
    final scalars = <StatItem>[];
    List<Map>? list;
    String? listKey;
    for (final e in result.entries) {
      if (e.key == 'ok' ||
          e.key.endsWith('_truncated') ||
          e.key.endsWith('_total_count')) {
        continue;
      }
      final v = e.value;
      if (v is List && v.isNotEmpty && v.first is Map && list == null) {
        list = v.cast<Map>();
        listKey = e.key;
      } else if (v is String || v is num || v is bool) {
        scalars.add(StatItem(labelKey: fieldKey(e.key), value: '$v'));
      } else if (v is List && v.every((x) => x is String)) {
        if (v.isNotEmpty) {
          scalars.add(StatItem(labelKey: fieldKey(e.key), value: v.join('، ')));
        }
      }
    }
    if (list != null) {
      final columns = <String>[
        for (final k in list.first.keys)
          if (list.first[k] is String || list.first[k] is num) '$k',
      ].take(maxColumns).toList();
      if (columns.isNotEmpty) {
        return TableResult(
          titleKey: titleKey,
          columnKeys: [for (final c in columns) fieldKey(c)],
          numericColumns: {
            for (var i = 0; i < columns.length; i++)
              if (list.first[columns[i]] is num || columns[i].endsWith('_text'))
                i,
          },
          rows: [
            for (final row in list.take(maxRows))
              [for (final c in columns) '${row[c] ?? ''}'],
          ],
          footer: scalars.take(4).toList(),
        );
      }
    }
    if (scalars.isEmpty && (listKey != null || result.length <= 1)) {
      return EmptyResult(titleKey: titleKey);
    }
    return StatsResult(titleKey: titleKey, items: scalars.take(8).toList());
  }

  static String fieldKey(String field) => 'ai_assistant.field.$field';
}
