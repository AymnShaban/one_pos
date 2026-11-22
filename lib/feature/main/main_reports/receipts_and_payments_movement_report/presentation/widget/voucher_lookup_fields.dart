import 'package:easy_localization/easy_localization.dart';

import '../../receipts_and_payments_movement_report_import.dart';

class ReceivedFromFilterField extends StatelessWidget {
  final VoidCallback onTap;

  const ReceivedFromFilterField({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReceivedFromBloc, ReceivedFromState>(
      builder: (context, state) {
        String displayValue = "";
        if (state.status == Status.success && state.selectedItem != null) {
          displayValue = state.selectedItem!;
        } else if (state.status == Status.loading) {
          displayValue = "loading".tr();
        }
        return FilterFieldTile(
          label: "received_from".tr(),
          value: displayValue,
          placeholder: "search".tr(),
          onTap: onTap,
        );
      },
    );
  }
}

class DeliveredToFilterField extends StatelessWidget {
  final VoidCallback onTap;

  const DeliveredToFilterField({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeliveredToBloc, DeliveredToState>(
      builder: (context, state) {
        String displayValue = "";
        if (state.status == Status.success && state.selectedItem != null) {
          displayValue = state.selectedItem!;
        } else if (state.status == Status.loading) {
          displayValue = "loading".tr();
        }
        return FilterFieldTile(
          label: "delivered_to".tr(),
          value: displayValue,
          placeholder: "search".tr(),
          onTap: onTap,
        );
      },
    );
  }
}

class ReportSourceFilterField extends StatelessWidget {
  final VoidCallback onTap;

  const ReportSourceFilterField({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReportSourceBloc, ReportSourceState>(
      builder: (context, state) {
        String displayValue = "";
        if (state.status == Status.success && state.selectedItem != null) {
          final selected = state.selectedReportSource;
          if (selected != null) {
            displayValue = context.locale.languageCode == 'ar'
                ? selected.name
                : selected.eName;
          }
        } else if (state.status == Status.loading) {
          displayValue = "loading".tr();
        }
        return FilterFieldTile(
          label: "report_source".tr(),
          value: displayValue,
          placeholder: "select_report_source".tr(),
          trailingIcon: Icons.keyboard_arrow_down,
          onTap: onTap,
        );
      },
    );
  }
}
