enum QuestionKind { freeText, choice, period }

class QuickReply {
  const QuickReply.key(String this.labelKey, {this.detail}) : label = null;
  const QuickReply.text(String this.label, {this.detail}) : labelKey = null;

  final String? labelKey;
  final String? label;

  final String? detail;

  @override
  bool operator ==(Object other) =>
      other is QuickReply &&
      other.labelKey == labelKey &&
      other.label == label &&
      other.detail == detail;

  @override
  int get hashCode => Object.hash(labelKey, label, detail);

  @override
  String toString() => 'QuickReply(${labelKey ?? label})';
}

class AssistantQuestion {
  const AssistantQuestion({
    required this.text,
    this.kind = QuestionKind.freeText,
    this.choices = const [],
    this.toolName,
    this.parameters = const [],
    this.offerCancel = false,
  });

  final String text;
  final QuestionKind kind;
  final List<QuickReply> choices;

  final String? toolName;
  final List<String> parameters;

  final bool offerCancel;

  AssistantQuestion copyWith({
    String? text,
    List<QuickReply>? choices,
    QuestionKind? kind,
    bool? offerCancel,
  }) => AssistantQuestion(
    text: text ?? this.text,
    kind: kind ?? this.kind,
    choices: choices ?? this.choices,
    toolName: toolName,
    parameters: parameters,
    offerCancel: offerCancel ?? this.offerCancel,
  );
}

typedef QuestionListener = void Function(AssistantQuestion question);
