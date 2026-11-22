/// Typed results the chat renders as CARDS, built by each tool's mapper from
/// the real endpoint response — never from the model's text — so the figures
/// the user sees cannot be hallucinated. Values are display-ready strings
/// (money already formatted with the shared `formatMoney`: amount, then
/// currency). Labels are localization KEYS (resolved by the widgets) or raw
/// data (names from the server).
library;

/// Visual tone for badges / trends.
enum ResultTone { neutral, success, warning, danger, info }

/// Icon hint for list rows / stats (mapped to Material icons by the UI).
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

  /// Localization key of the card title (e.g. `ai_assistant.card_low_stock`).
  final String titleKey;

  /// Named args for [titleKey] (e.g. `{'count': '3'}`).
  final Map<String, String> titleArgs;

  /// Compact description for tests / debug (no personal data beyond what the
  /// card itself shows).
  Map<String, Object?> toJson();
}

/// One key figure.
class StatItem {
  const StatItem({
    required this.labelKey,
    required this.value,
    this.emphasized = false,
    this.tone = ResultTone.neutral,
  });

  /// Localization key of the label.
  final String labelKey;
  final String value;

  /// The grand number (rendered larger).
  final bool emphasized;
  final ResultTone tone;

  Map<String, Object?> toJson() => {
    'label': labelKey,
    'value': value,
    if (emphasized) 'emphasized': true,
    if (tone != ResultTone.neutral) 'tone': tone.name,
  };
}

/// A set of key/value figures (sales summary, cash status, profit…).
class StatsResult extends AssistantUiResult {
  const StatsResult({
    required super.titleKey,
    super.titleArgs,
    required this.items,
    this.subtitle,
  });

  final List<StatItem> items;

  /// Raw subtitle (e.g. a date range already formatted).
  final String? subtitle;

  @override
  Map<String, Object?> toJson() => {
    'type': 'stats',
    'title': titleKey,
    if (subtitle != null) 'subtitle': subtitle,
    'items': [for (final i in items) i.toJson()],
  };
}

/// One row of a [ListResult].
class ListRow {
  const ListRow({
    required this.title,
    this.subtitle,
    this.value,
    this.badge,
    this.badgeTone = ResultTone.neutral,
    this.icon = ResultIcon.product,
  });

  /// Raw data (e.g. product name).
  final String title;

  /// Raw, already-localized text (e.g. "Min: 10"), built by the mapper with
  /// localization keys resolved at render time via [ListRowText].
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

/// Text that is either a raw string or a localization key + named args
/// (e.g. key `ai_assistant.row_remaining`, args `{'n': '4'}` → "متبقي 4").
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

/// Ranked or plain list (top selling, low stock, today's invoices…).
class ListResult extends AssistantUiResult {
  const ListResult({
    required super.titleKey,
    super.titleArgs,
    required this.rows,
    this.ranked = false,
    this.totalCount,
  });

  final List<ListRow> rows;

  /// Show 1, 2, 3… instead of icons.
  final bool ranked;

  /// Rows available before capping (for "showing N of M").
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

/// Small table (invoice items, statement lines, branch profit rows…).
class TableResult extends AssistantUiResult {
  const TableResult({
    required super.titleKey,
    super.titleArgs,
    required this.columnKeys,
    required this.rows,
    this.numericColumns = const {},
    this.footer = const [],
  });

  /// Localization keys of the column headers.
  final List<String> columnKeys;
  final List<List<String>> rows;

  /// Column indexes laid out LTR / end-aligned (numbers, money).
  final Set<int> numericColumns;

  /// Totals under the table.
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

/// Details of one entity (invoice, customer, product) + optional line table.
class EntityResult extends AssistantUiResult {
  const EntityResult({
    required super.titleKey,
    super.titleArgs,
    required this.heading,
    this.icon = ResultIcon.invoice,
    this.fields = const [],
    this.table,
  });

  /// Raw heading (e.g. "#10316" or the customer name).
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

/// "No results" (empty list / nothing found for the period).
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

/// Status of one tool call inside an assistant message.
/// `needsInput`: the call stopped to ask the user (missing / invalid /
/// ambiguous value). Not rendered as a chip — the question replaces it.
enum ToolRunState { running, done, failed, needsInput }

class ToolStatus {
  const ToolStatus({required this.toolName, required this.state, this.result});

  final String toolName;
  final ToolRunState state;

  /// The card for this call (null while running / on failure).
  final AssistantUiResult? result;

  ToolStatus copyWith({ToolRunState? state, AssistantUiResult? result}) =>
      ToolStatus(
        toolName: toolName,
        state: state ?? this.state,
        result: result ?? this.result,
      );
}
