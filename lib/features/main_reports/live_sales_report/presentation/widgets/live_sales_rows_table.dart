part of '../../live_sales_report_imports.dart';

class _RowsTableHeader extends StatelessWidget {
  const _RowsTableHeader();

  @override
  Widget build(BuildContext context) {
    final headerStyle = TextStyle(
      fontSize: 12.sp,
      fontWeight: FontWeight.bold,
      color: _liveSalesNavyText,
    );
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xffEDF1FA),
        borderRadius: BorderRadius.vertical(top: Radius.circular(14.r)),
      ),
      child: _TableRowCells(
        style: headerStyle,
        cells: [
          'live_sales_report.invoice'.tr(),
          'live_sales_report.qty'.tr(),
          'live_sales_report.value'.tr(),
        ],
      ),
    );
  }
}

class _RowsTableBody extends StatelessWidget {
  final List<SalesMovementsReportRow> rows;

  const _RowsTableBody({required this.rows});

  @override
  Widget build(BuildContext context) {
    final cellStyle = TextStyle(fontSize: 12.sp, color: _liveSalesText);
    return SliverList.builder(
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
          color: index.isEven ? const Color(0xffF5F6FA) : Colors.white,
          child: _TableRowCells(
            style: cellStyle,
            cells: [row.blNo, row.qty, row.finalValue],
          ),
        );
      },
    );
  }
}

class _TableRowCells extends StatelessWidget {
  final List<String> cells;
  final TextStyle style;

  const _TableRowCells({required this.cells, required this.style});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: cells
          .map(
            (cell) => Expanded(
              child: Text(cell, style: style, textAlign: TextAlign.center),
            ),
          )
          .toList(),
    );
  }
}

class _PaymentMethodChips extends StatelessWidget {
  final String raw;

  const _PaymentMethodChips({required this.raw});

  static final _trailingNumber = RegExp(
    r'^(.*?)[\s:،]*(-?[\d,]+(?:\.\d+)?)\s*$',
  );
  static final _separators = RegExp(r'[\n|;،]+');
  static final _trailingColon = RegExp(r'[:\s]+$');

  List<(String, String)> _parse() {
    return raw
        .split(_separators)
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .map((t) {
          final m = _trailingNumber.firstMatch(t);
          if (m != null && m.group(1)!.trim().isNotEmpty) {
            return (
              m.group(1)!.trim().replaceAll(_trailingColon, ''),
              m.group(2)!,
            );
          }
          return ('', t);
        })
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    if (raw.trim().isEmpty) return const SizedBox.shrink();
    final methods = _parse();
    return Padding(
      padding: EdgeInsets.all(10.w),
      child: Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        alignment: WrapAlignment.center,
        children: methods
            .map((m) => _PaymentMethodChip(label: m.$1, amount: m.$2))
            .toList(),
      ),
    );
  }
}

class _PaymentMethodChip extends StatelessWidget {
  final String label;
  final String amount;

  const _PaymentMethodChip({required this.label, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: 90.w),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: const Color(0xffE9EFFF),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xffD4DEF8)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label.isNotEmpty) ...[
            Text(
              label,
              style: TextStyle(fontSize: 11.sp, color: const Color(0xff6B7A99)),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 2.h),
          ],
          Text(
            amount,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: _liveSalesNavyText,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
