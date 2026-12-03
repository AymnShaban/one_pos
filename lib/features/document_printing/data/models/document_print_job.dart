part of '../../document_printing_imports.dart';

typedef DocumentBuilder = Widget Function(DocumentContext context);

class DocumentPrintJob {
  const DocumentPrintJob({
    required this.type,
    required this.context,
    required this.reference,
    required this.builder,
    this.isEmpty = false,
  });

  final PrintableDocumentType type;

  final DocumentContext context;

  final String reference;

  final DocumentBuilder builder;

  final bool isEmpty;

  ReceiptPaperWidth get paper => context.paper;

  String get id => '${type.key}:$reference';

  String get fileName => fileNameFor(type, context.generatedAt);

  Widget build() => builder(context);

  static String fileNameFor(PrintableDocumentType type, DateTime at) {
    final stamp =
        '${at.year}${AppDateFormat.twoDigits(at.month)}${AppDateFormat.twoDigits(at.day)}'
        '_${AppDateFormat.twoDigits(at.hour)}${AppDateFormat.twoDigits(at.minute)}';
    return '${type.key}_$stamp';
  }
}
