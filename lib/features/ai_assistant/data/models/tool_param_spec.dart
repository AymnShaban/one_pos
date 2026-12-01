enum ParamKind { text, integer, choice, period, lookup }

typedef L10n = Map<String, String>;

String pickLang(L10n text, String languageCode) =>
    text[languageCode] ?? text['en'] ?? text.values.first;

class ParamOption {
  const ParamOption(this.value, this.labelKey);

  final String value;

  final String labelKey;
}

class ParamSpec {
  const ParamSpec(
    this.name, {
    required this.kind,
    required this.label,
    required this.question,
    this.required = false,
    this.defaultText,
    this.schemaKeys,
    this.lookupVia,
    this.options = const [],
    this.validation,
  });

  final String name;
  final ParamKind kind;
  final bool required;

  final String? defaultText;

  final List<String>? schemaKeys;

  final String? lookupVia;

  final List<ParamOption> options;

  final String? validation;

  final L10n label;
  final L10n question;

  List<String> get keys => schemaKeys ?? [name];

  Map<String, Object?> hint(String languageCode) => {
    'parameter': name,
    'label': pickLang(label, languageCode),
    'ask': pickLang(question, languageCode),
    'kind': kind.name,
    if (options.isNotEmpty) 'options': [for (final o in options) o.value],
    if (lookupVia != null) 'resolved_via': lookupVia,
    if (validation != null) 'rule': validation,
  };
}
