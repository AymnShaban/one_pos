import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/widgets/state_views/state_views.dart';
import '../../customer_account_imports.dart';
import 'statement_filter_fields.dart';

class StatementReportSourcesField extends StatelessWidget {
  const StatementReportSourcesField({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatementSectionLabel(title: 'report_sources'.tr()),
        BlocBuilder<CustomerAccountReportSourceBloc, CustomerAccountReportSourceState>(
          builder: (context, state) {
            final bloc = context.read<CustomerAccountReportSourceBloc>();
            if (state.status == Status.loading) return const AppLoadingField();
            if (state.status == Status.failure) {
              return AppErrorField(
                message: state.errorMessage ?? 'error_loading_report_sources'.tr(),
                onRetry: () => bloc.add(LoadCustomerAccountReportSources()),
              );
            }
            final sources = state.items;
            return ReportSourcesMultiSelect(
              placeholder: 'select_sources'.tr(),
              icon: Icons.source,
              options: sources.map((e) => e.text).toList(),
              selectedNames: sources
                  .where((e) => state.selectedItems.contains(e.value))
                  .map((e) => e.text)
                  .toList(),
              onChanged: (selectedValues) {
                bloc.add(ClearCustomerAccountReportSources());
                for (final source in sources) {
                  if (selectedValues.contains(source.text)) {
                    bloc.add(SelectCustomerAccountReportSource(value: source.value));
                  }
                }
              },
              onClear: state.selectedItems.isNotEmpty
                  ? () => bloc.add(ClearCustomerAccountReportSources())
                  : null,
            );
          },
        ),
        SizedBox(height: 16.h),
      ],
    );
  }
}

class ReportSourcesMultiSelect extends StatefulWidget {
  const ReportSourcesMultiSelect({
    super.key,
    required this.placeholder,
    required this.icon,
    required this.options,
    required this.selectedNames,
    required this.onChanged,
    this.onClear,
  });

  final String placeholder;
  final IconData icon;
  final List<String> options;
  final List<String> selectedNames;
  final ValueChanged<List<String>> onChanged;
  final VoidCallback? onClear;

  @override
  State<ReportSourcesMultiSelect> createState() => _ReportSourcesMultiSelectState();
}

class _ReportSourcesMultiSelectState extends State<ReportSourcesMultiSelect> {
  bool _isExpanded = false;

  void _toggleOption(String option, bool isSelected) {
    final newSelected = List<String>.from(widget.selectedNames);
    isSelected ? newSelected.remove(option) : newSelected.add(option);
    widget.onChanged(newSelected);
  }

  @override
  Widget build(BuildContext context) {
    final selectedNames = widget.selectedNames;
    final options = widget.options;
    final isAllSelected = options.isNotEmpty && selectedNames.length == options.length;
    final iconConstraints = BoxConstraints(minWidth: 28.w, minHeight: 28.h);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(widget.icon, color: AppColors.blue, size: 18.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  selectedNames.isEmpty
                      ? widget.placeholder
                      : '${selectedNames.length} ${'selected'.tr()}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: selectedNames.isEmpty ? AppColors.textMuted : AppColors.textDark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              InkWell(
                onTap: () => widget.onChanged(isAllSelected ? [] : List<String>.from(options)),
                child: Row(
                  children: [
                    Icon(
                      isAllSelected ? Icons.check_box : Icons.check_box_outline_blank,
                      color: AppColors.blue,
                      size: 20.sp,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'select_all'.tr(),
                      style: TextStyle(fontSize: 12.sp, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              IconButton(
                icon: Icon(
                  _isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: AppColors.textMuted,
                  size: 24.sp,
                ),
                onPressed: () => setState(() => _isExpanded = !_isExpanded),
                padding: EdgeInsets.zero,
                constraints: iconConstraints,
              ),
              if (widget.onClear != null)
                IconButton(
                  icon: Icon(Icons.close, color: AppColors.textMuted, size: 18.sp),
                  onPressed: widget.onClear,
                  padding: EdgeInsets.zero,
                  constraints: iconConstraints,
                ),
            ],
          ),
          if (_isExpanded && options.isNotEmpty) ...[
            SizedBox(height: 12.h),
            for (final option in options)
              _SourceOptionTile(
                label: option,
                isSelected: selectedNames.contains(option),
                onTap: () => _toggleOption(option, selectedNames.contains(option)),
              ),
          ],
        ],
      ),
    );
  }
}

class _SourceOptionTile extends StatelessWidget {
  const _SourceOptionTile({required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.check_box : Icons.check_box_outline_blank,
              color: isSelected ? AppColors.blue : AppColors.textMuted,
              size: 20.sp,
            ),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                color: isSelected ? AppColors.blue : AppColors.textDark,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
