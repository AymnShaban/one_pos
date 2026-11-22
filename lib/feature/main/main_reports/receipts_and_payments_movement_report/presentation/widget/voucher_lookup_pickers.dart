import 'package:easy_localization/easy_localization.dart';

import '../../../invoices_profit/presentation/widget/lookup_picker_dialog.dart';
import '../../receipts_and_payments_movement_report_import.dart';

void showReceivedFromLookupPicker(BuildContext context) {
  final bloc = context.read<ReceivedFromBloc>();
  final state = bloc.state;
  showLookupPicker<ReceivedFromModel>(
    context: context,
    title: "received_from".tr(),
    items: state.items,
    isSelected: (item) => state.selectedItem == item.name,
    titleBuilder: (item) => item.name,
    onSelected: (item) => bloc.add(SelectReceivedFrom(name: item.name)),
  );
}

void showDeliveredToLookupPicker(BuildContext context) {
  final bloc = context.read<DeliveredToBloc>();
  final state = bloc.state;
  showLookupPicker<DeliveredToModel>(
    context: context,
    title: "delivered_to".tr(),
    items: state.items,
    isSelected: (item) => state.selectedItem == item.name,
    titleBuilder: (item) => item.name,
    onSelected: (item) => bloc.add(SelectDeliveredTo(name: item.name)),
  );
}

void showReportSourceLookupPicker(BuildContext context) {
  final bloc = context.read<ReportSourceBloc>();
  final state = bloc.state;
  showLookupPicker<ReportSourceModel>(
    context: context,
    title: "select_report_source".tr(),
    items: state.items,
    isSelected: (item) => state.selectedItem == item.frmNum,
    titleBuilder: (item) =>
        context.locale.languageCode == 'ar' ? item.name : item.eName,
    subtitleBuilder: (item) => item.type.toString(),
    onSelected: (item) => bloc.add(SelectReportSource(frmNum: item.frmNum)),
  );
}
