part of '../../../document_printing_imports.dart';

class DocumentDivider extends StatelessWidget {
  const DocumentDivider({super.key, required this.context, this.solid = false});

  final DocumentContext context;

  final bool solid;

  @override
  Widget build(BuildContext buildContext) {
    final thickness = context.isThermal ? 2.0 : 1.5;
    return solid
        ? Container(height: thickness, color: Colors.black)
        : ReceiptDashedLine(
            color: Colors.black,
            thickness: thickness,
            dash: 8,
            gap: 5,
          );
  }
}

class DocumentSectionTitle extends StatelessWidget {
  const DocumentSectionTitle({
    super.key,
    required this.context,
    required this.text,
  });

  final DocumentContext context;

  final String text;

  @override
  Widget build(BuildContext buildContext) {
    final t = context.type;
    return Padding(
      padding: EdgeInsets.only(top: t.gap, bottom: t.gap / 2),
      child: Text(text, style: t.headingStyle),
    );
  }
}

class DocumentInfoRow extends StatelessWidget {
  const DocumentInfoRow({
    super.key,
    required this.context,
    required this.label,
    required this.value,
    this.numeric = false,
    this.bold = false,
    this.small = false,
  });

  final DocumentContext context;

  final String label;

  final String value;

  final bool numeric;

  final bool bold;

  final bool small;

  @override
  Widget build(BuildContext buildContext) {
    final t = context.type;
    final base = small ? t.smallStyle : t.bodyStyle;
    final style = bold ? base.copyWith(fontWeight: FontWeight.w700) : base;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: t.gap / 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: context.isNarrow ? 5 : 4,
            child: Text(label, style: style),
          ),
          SizedBox(width: t.gap),
          Expanded(
            flex: 6,
            child: numeric
                ? DocumentNumber(value, style: style)
                : Text(
                    value,
                    style: style,
                    textAlign: DocumentNumber.endOf(buildContext),
                  ),
          ),
        ],
      ),
    );
  }
}

class DocumentFiltersBlock extends StatelessWidget {
  const DocumentFiltersBlock({
    super.key,
    required this.context,
    required this.filters,
  });

  final DocumentContext context;

  final List<DocumentFilterEntry> filters;

  @override
  Widget build(BuildContext buildContext) {
    if (filters.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DocumentSectionTitle(
          context: context,
          text: 'document_printing.filters'.tr(),
        ),
        ...filters.map(
          (f) => DocumentInfoRow(
            context: context,
            label: f.label,
            value: f.value,
            small: true,
          ),
        ),
      ],
    );
  }
}

class DocumentEmptyNote extends StatelessWidget {
  const DocumentEmptyNote({super.key, required this.context, this.text});

  final DocumentContext context;

  final String? text;

  @override
  Widget build(BuildContext buildContext) {
    final t = context.type;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: t.gap * 2),
      child: Text(
        text ?? 'document_printing.no_records'.tr(),
        textAlign: TextAlign.center,
        style: t.bodyBold,
      ),
    );
  }
}

class DocumentFooter extends StatelessWidget {
  const DocumentFooter({super.key, required this.context});

  final DocumentContext context;

  @override
  Widget build(BuildContext buildContext) {
    final t = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReceiptSignatureBlock(fontSize: t.body, gap: t.gap),
        SizedBox(height: t.gap),
        DocumentDivider(context: context),
        SizedBox(height: t.gap / 2),
        Text(
          'document_printing.end_of_document'.tr(),
          textAlign: TextAlign.center,
          style: t.smallStyle,
        ),
        ...ReceiptBranding.lines.map(
          (line) => Text(
            line,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: t.style(t.small - 2),
          ),
        ),
      ],
    );
  }
}
