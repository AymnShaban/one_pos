library;

part 'assistant_action_result.dart';

enum ResultTone { neutral, success, warning, danger, info }

enum ResultIcon {
  product,
  invoice,
  customer,
  money,
  branch,
  store,
  chart,
  receipt,
  payment,
  calendar,
  category,
  cash,
}

sealed class AssistantUiResult {
  const AssistantUiResult({required this.titleKey, this.titleArgs = const {}});

  final String titleKey;

  final Map<String, String> titleArgs;

  Map<String, Object?> toJson();
}

class StatItem {
  const StatItem({
    required this.labelKey,
    required this.value,
    this.emphasized = false,
    this.tone = ResultTone.neutral,
  });

  final String labelKey;
  final String value;

  final bool emphasized;
  final ResultTone tone;

  Map<String, Object?> toJson() => {
    'label': labelKey,
    'value': value,
    if (emphasized) 'emphasized': true,
    if (tone != ResultTone.neutral) 'tone': tone.name,
  };
}

class StatsResult extends AssistantUiResult {
  const StatsResult({
    required super.titleKey,
    super.titleArgs,
    required this.items,
    this.subtitle,
  });

  final List<StatItem> items;

  final String? subtitle;

  Iterable<StatItem> get emphasizedItems => items.where((i) => i.emphasized);

  List<StatItem> get regularItems =>
      items.where((i) => !i.emphasized).toList(growable: false);

  @override
  Map<String, Object?> toJson() => {
    'type': 'stats',
    'title': titleKey,
    if (subtitle != null) 'subtitle': subtitle,
    'items': [for (final i in items) i.toJson()],
  };
}

class ListRow {
  const ListRow({
    required this.title,
    this.subtitle,
    this.value,
    this.badge,
    this.badgeTone = ResultTone.neutral,
    this.icon = ResultIcon.product,
  });

  final String title;

  final ListRowText? subtitle;
  final String? value;
  final ListRowText? badge;
  final ResultTone badgeTone;
  final ResultIcon icon;

  Map<String, Object?> toJson() => {
    'title': title,
    if (subtitle != null) 'subtitle': subtitle!.toJson(),
    if (value != null) 'value': value,
    if (badge != null) 'badge': badge!.toJson(),
    if (badgeTone != ResultTone.neutral) 'tone': badgeTone.name,
  };
}

class ListRowText {
  const ListRowText.raw(String this.raw) : key = null, args = const {};
  const ListRowText.key(String this.key, [this.args = const {}]) : raw = null;

  final String? raw;
  final String? key;
  final Map<String, String> args;

  Map<String, Object?> toJson() => raw != null
      ? {'raw': raw}
      : {'key': key, if (args.isNotEmpty) 'args': args};
}

class ListResult extends AssistantUiResult {
  const ListResult({
    required super.titleKey,
    super.titleArgs,
    required this.rows,
    this.ranked = false,
    this.totalCount,
    this.subtitle,
  });

  final String? subtitle;

  final List<ListRow> rows;

  final bool ranked;

  final int? totalCount;

  @override
  Map<String, Object?> toJson() => {
    'type': 'list',
    'title': titleKey,
    if (ranked) 'ranked': true,
    if (totalCount != null) 'total': totalCount,
    'rows': [for (final r in rows) r.toJson()],
  };
}

class TableResult extends AssistantUiResult {
  const TableResult({
    required super.titleKey,
    super.titleArgs,
    required this.columnKeys,
    required this.rows,
    this.numericColumns = const {},
    this.footer = const [],
  });

  final List<String> columnKeys;
  final List<List<String>> rows;

  final Set<int> numericColumns;

  final List<StatItem> footer;

  @override
  Map<String, Object?> toJson() => {
    'type': 'table',
    'title': titleKey,
    'columns': columnKeys,
    'rows': rows,
    if (footer.isNotEmpty) 'footer': [for (final f in footer) f.toJson()],
  };
}

class EntityResult extends AssistantUiResult {
  const EntityResult({
    required super.titleKey,
    super.titleArgs,
    required this.heading,
    this.icon = ResultIcon.invoice,
    this.fields = const [],
    this.table,
  });

  final String heading;
  final ResultIcon icon;
  final List<StatItem> fields;
  final TableResult? table;

  @override
  Map<String, Object?> toJson() => {
    'type': 'entity',
    'title': titleKey,
    'heading': heading,
    'fields': [for (final f in fields) f.toJson()],
    if (table != null) 'table': table!.toJson(),
  };
}

class EmptyResult extends AssistantUiResult {
  const EmptyResult({
    required super.titleKey,
    super.titleArgs,
    this.messageKey = 'ai_assistant.card_empty',
  });

  final String messageKey;

  @override
  Map<String, Object?> toJson() => {
    'type': 'empty',
    'title': titleKey,
    'message': messageKey,
  };
}

enum ToolRunState {
  running,
  done,
  failed,
  needsInput,
  awaitingConfirmation,
  cancelled,
}

class ToolStatus {
  const ToolStatus({
    required this.toolName,
    required this.state,
    this.result,
    this.evidence,
  });

  final String toolName;
  final ToolRunState state;

  final AssistantUiResult? result;

  final String? evidence;

  ToolStatus copyWith({ToolRunState? state, AssistantUiResult? result}) =>
      ToolStatus(
        toolName: toolName,
        state: state ?? this.state,
        result: result ?? this.result,
        evidence: evidence,
      );
}
