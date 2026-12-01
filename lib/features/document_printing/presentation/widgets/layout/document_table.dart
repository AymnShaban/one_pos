part of '../../../document_printing_imports.dart';

class DocumentColumn {
  const DocumentColumn(this.label, {this.flex = 2, this.numeric = false});

  final String label;

  final int flex;

  final bool numeric;
}

class DocumentTable extends StatelessWidget {
  const DocumentTable({
    super.key,
    required this.context,
    required this.columns,
    required this.rows,
    this.totals,
  });

  final DocumentContext context;

  final List<DocumentColumn> columns;

  final List<List<String>> rows;

  final List<String>? totals;

  @override
  Widget build(BuildContext buildContext) {
    final t = context.type;
    final line = BorderSide(
      color: Colors.black,
      width: context.isThermal ? 1.5 : 1,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _row(
          buildContext,
          columns.map((c) => c.label).toList(),
          t.bodyBold,
          Border(top: line, bottom: line),
        ),
        ...rows.map(
          (cells) => _row(
            buildContext,
            cells,
            t.bodyStyle,
            Border(
              bottom: BorderSide(color: Colors.black26, width: line.width),
            ),
          ),
        ),
        if (totals != null)
          _row(
            buildContext,
            totals!,
            t.bodyBold,
            Border(top: line, bottom: line),
          ),
      ],
    );
  }

  Widget _row(
    BuildContext buildContext,
    List<String> cells,
    TextStyle style,
    Border border,
  ) {
    final t = context.type;
    return Container(
      decoration: BoxDecoration(border: border),
      padding: EdgeInsets.symmetric(vertical: t.gap / 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(
          columns.length,
          (c) => Expanded(
            flex: columns[c].flex,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: t.gap / 2),
              child: columns[c].numeric
                  ? DocumentNumber(
                      c < cells.length ? cells[c] : '',
                      style: style,
                    )
                  : Text(c < cells.length ? cells[c] : '', style: style),
            ),
          ),
        ),
      ),
    );
  }
}
