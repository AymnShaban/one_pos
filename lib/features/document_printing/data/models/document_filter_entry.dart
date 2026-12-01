part of '../../document_printing_imports.dart';

class DocumentFilterEntry extends Equatable {
  const DocumentFilterEntry({required this.label, required this.value});

  final String label;

  final String value;

  static List<DocumentFilterEntry> compact(List<DocumentFilterEntry?> all) => [
    for (final e in all)
      if (e != null && e.value.trim().isNotEmpty) e,
  ];

  @override
  List<Object?> get props => [label, value];
}

class DocumentReportFilters extends Equatable {
  const DocumentReportFilters({
    required this.fromDate,
    required this.toDate,
    this.entries = const [],
  });

  final DateTime fromDate;

  final DateTime toDate;

  final List<DocumentFilterEntry> entries;

  String get period => DocumentDates.range(fromDate, toDate);

  static DocumentFilterEntry entry(String labelKey, String? value) =>
      DocumentFilterEntry(label: labelKey.tr(), value: value ?? '');

  static DocumentFilterEntry flag(String labelKey, bool value) =>
      entry(labelKey, (value ? 'yes' : 'no').tr());

  @override
  List<Object?> get props => [fromDate, toDate, entries];
}
