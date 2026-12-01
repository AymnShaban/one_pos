import 'package:easy_localization/easy_localization.dart';

import '../../customer_account_imports.dart';
import '../../../main_reports/shared/presentation/widgets/report_filter_layout.dart';
import '../../../main_reports/shared/presentation/widgets/report_multi_select_field.dart';

class StatementReportSourcesField extends StatelessWidget {
  const StatementReportSourcesField({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReportFilterSectionLabel('report_sources'.tr()),
        BlocBuilder<
          CustomerAccountReportSourceBloc,
          CustomerAccountReportSourceState
        >(
          builder: (context, state) {
            final bloc = context.read<CustomerAccountReportSourceBloc>();
            final selected = state.selectedItems;
            void select(Set<int> values) =>
                bloc.add(SetCustomerAccountReportSources(values: values));
            return ReportMultiSelectField<
              CustomerAccountReportSourceModel,
              int
            >(
              icon: Icons.source,
              placeholder: 'select_sources'.tr(),
              collapsible: true,
              initiallyExpanded: false,
              showClearButton: true,
              items: state.items,
              idOf: (e) => e.value,
              labelOf: (e) => e.text,
              selectedIds: selected,
              isLoading: state.status == Status.loading,
              errorMessage: state.status == Status.failure
                  ? (state.errorMessage ?? 'error_loading_report_sources'.tr())
                  : null,
              onRetry: () => bloc.add(const LoadCustomerAccountReportSources()),
              onToggle: (source) {
                final values = Set<int>.from(selected);
                if (!values.remove(source.value)) values.add(source.value);
                select(values);
              },
              onSelectAll: () =>
                  select(state.items.map((e) => e.value).toSet()),
              onDeselectAll: () => select(<int>{}),
              onClear: () => bloc.add(ClearCustomerAccountReportSources()),
            );
          },
        ),
        SizedBox(height: 12.h),
      ],
    );
  }
}
