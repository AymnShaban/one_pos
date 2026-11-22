part of '../../live_sales_report_imports.dart';

enum _OptionKind { branchCurrency, weight }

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
          Row(
            children: [
              Expanded(
                child: _DateField(
                  label: 'live_sales_report.from_date'.tr(),
                  value: fromDate,
                  onPicked: onFromPicked,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _DateField(
                  label: 'live_sales_report.to_date'.tr(),
                  value: toDate,
                  onPicked: onToPicked,
                ),
              ),
            ],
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

class _DateField extends StatelessWidget {
  final String label;
  final DateTime value;
  final void Function(DateTime) onPicked;

  const _DateField({
    required this.label,
    required this.value,
    required this.onPicked,
  });

  String get _formatted => '${value.year}/'
      '${value.month.toString().padLeft(2, '0')}/'
      '${value.day.toString().padLeft(2, '0')}';

  Future<void> _pick(BuildContext context) async {
    final picked = await AppDatePicker.show(
      context: context,
      initialDate: value,
    );
    if (picked != null) {
      onPicked(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12.sp, color: _liveSalesMuted),
        ),
        SizedBox(height: 4.h),
        InkWell(
          borderRadius: BorderRadius.circular(8.r),
          onTap: () => _pick(context),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: Colors.grey.shade300),
              color: Colors.white,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: _liveSalesMuted,
                ),
                SizedBox(width: 6.w),
                Text(
                  _formatted,
                  style: TextStyle(fontSize: 13.sp, color: Colors.black),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
