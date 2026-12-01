part of '../../live_sales_report_imports.dart';

enum _OptionKind { branchCurrency, weight }

String _formatDate(DateTime value) =>
    '${value.year}/'
    '${value.month.toString().padLeft(2, '0')}/'
    '${value.day.toString().padLeft(2, '0')}';

class _OptionsCard extends StatelessWidget {
  final bool showInBranchCurrency;
  final bool showWeight;
  final void Function(_OptionKind kind, bool value) onChanged;

  const _OptionsCard({
    required this.showInBranchCurrency,
    required this.showWeight,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: null,
      child: Row(
        children: [
          Expanded(
            child: _CheckRow(
              label: 'live_sales_report.show_in_branch_currency'.tr(),
              value: showInBranchCurrency,
              onChanged: (v) =>
                  onChanged(_OptionKind.branchCurrency, v ?? false),
            ),
          ),
          Expanded(
            child: _CheckRow(
              label: 'live_sales_report.show_weight'.tr(),
              value: showWeight,
              onChanged: (v) => onChanged(_OptionKind.weight, v ?? false),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateRangeCard extends StatelessWidget {
  final DateTime fromDate;
  final DateTime toDate;
  final void Function(DateTime) onFromPicked;
  final void Function(DateTime) onToPicked;
  final VoidCallback onPreview;

  const _DateRangeCard({
    required this.fromDate,
    required this.toDate,
    required this.onFromPicked,
    required this.onToPicked,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: null,
      child: Column(
        children: [
          ReportDateRangeRow(
            fromDate: fromDate,
            toDate: toDate,
            onFromChanged: onFromPicked,
            onToChanged: onToPicked,
            fromLabel: 'live_sales_report.from_date'.tr(),
            toLabel: 'live_sales_report.to_date'.tr(),
            formatter: _formatDate,
          ),
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onPreview,
              icon: const Icon(Icons.search, color: Colors.white, size: 18),
              label: Text(
                'live_sales_report.preview'.tr(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _liveSalesPrimary,
                padding: EdgeInsets.symmetric(vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
