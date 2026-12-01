import 'package:easy_localization/easy_localization.dart';

import '../../invoice_profit_imports.dart';
import '../../../shared/presentation/widgets/report_lookup_picker_dialog.dart';

bool _isArabic(BuildContext context) => context.isArabic;

void showParentAccountLookupPicker(
  BuildContext context, {
  required ValueChanged<int> onSelected,
}) {
  final bloc = context.read<ParentAccountsBloc>();
  final state = bloc.state;
  showLookupPicker<ParentAccountModel>(
    context: context,
    title: "select_parent_account".tr(),
    items: state.parentAccounts,
    isSelected: (item) => state.selectedParentAccountId == item.acID,
    titleBuilder: (item) => _isArabic(context) ? item.acName : item.acEName,
    subtitleBuilder: (item) => item.acCode,
    onSelected: (item) {
      bloc.add(SelectParentAccount(parentAccountId: item.acID));
      onSelected(item.acID);
    },
  );
}

void showUserLookupPicker(BuildContext context) {
  final bloc = context.read<UsersBloc>();
  final state = bloc.state;
  showLookupPicker<UserModel>(
    context: context,
    title: "select_user".tr(),
    items: state.users,
    isSelected: (item) => state.selectedUserName == item.fullUserName,
    titleBuilder: (item) => item.fullUserName,
    onSelected: (item) => bloc.add(SelectUser(userName: item.fullUserName)),
  );
}

void showPayWayLookupPicker(BuildContext context) {
  final bloc = context.read<PayWaysBloc>();
  final state = bloc.state;
  showLookupPicker<PayWayModel>(
    context: context,
    title: "select_pay_way".tr(),
    items: state.payWays,
    isSelected: (item) => state.selectedPayWayId == item.pwid,
    titleBuilder: (item) => _isArabic(context) ? item.name_PW : item.eName_PW,
    onSelected: (item) => bloc.add(SelectPayWay(payWayId: item.pwid)),
  );
}

void showBillSourceLookupPicker(
  BuildContext context, {
  required ValueChanged<int> onSelected,
}) {
  final bloc = context.read<BillSourcesBloc>();
  final state = bloc.state;
  if (state.status != Status.success || state.billSources.isEmpty) {
    showNoDataSnackBar(context);
    return;
  }
  showLookupPicker<BillSourceModel>(
    context: context,
    title: "select_bill_source".tr(),
    items: state.billSources,
    isSelected: (item) => state.isAllSelected
        ? item.code == 0
        : state.selectedBillSourceId == item.code,
    titleBuilder: (item) => _isArabic(context) ? item.arName : item.latinName,
    onSelected: (item) {
      bloc.add(SelectBillSource(billSourceId: item.code));
      onSelected(item.code);
    },
  );
}
