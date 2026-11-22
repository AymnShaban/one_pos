import 'package:easy_localization/easy_localization.dart';

import '../../invoice_profit_imports.dart';

bool _isArabic(BuildContext context) => context.locale.languageCode == 'ar';

class ParentAccountFilterField extends StatelessWidget {
  final VoidCallback onTap;

  const ParentAccountFilterField({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParentAccountsBloc, ParentAccountsState>(
      builder: (context, state) {
        String displayValue = "";
        if (state.status == Status.success &&
            state.selectedParentAccount != null) {
          displayValue = _isArabic(context)
              ? state.selectedParentAccount!.acName
              : state.selectedParentAccount!.acEName;
        }
        return FilterFieldTile(
          label: "account".tr(),
          value: displayValue,
          placeholder: "select_parent_account".tr(),
          onTap: onTap,
        );
      },
    );
  }
}

class CustomerFilterField extends StatelessWidget {
  final VoidCallback onTap;

  const CustomerFilterField({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CustomersBloc, CustomersState>(
      builder: (context, state) {
        String displayValue = "";
        if (state.status == Status.success && state.selectedCustomer != null) {
          displayValue = _isArabic(context)
              ? state.selectedCustomer!.acName
              : state.selectedCustomer!.acEName;
        }
        return FilterFieldTile(
          label: "client".tr(),
          value: displayValue,
          placeholder: "select_client".tr(),
          onTap: onTap,
        );
      },
    );
  }
}

class UserFilterField extends StatelessWidget {
  final VoidCallback onTap;

  const UserFilterField({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UsersBloc, UsersState>(
      builder: (context, state) {
        String displayValue = "";
        if (state.status == Status.success && state.selectedUser != null) {
          displayValue = state.selectedUser!.fullUserName;
        } else if (state.status == Status.loading) {
          displayValue = "loading".tr();
        }
        return FilterFieldTile(
          label: "user".tr(),
          value: displayValue,
          placeholder: "select_user".tr(),
          onTap: onTap,
        );
      },
    );
  }
}

class PayWayFilterField extends StatelessWidget {
  final VoidCallback onTap;

  const PayWayFilterField({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PayWaysBloc, PayWaysState>(
      builder: (context, state) {
        String displayValue = "";
        if (state.status == Status.success && state.selectedPayWay != null) {
          displayValue = _isArabic(context)
              ? state.selectedPayWay!.name_PW
              : state.selectedPayWay!.eName_PW;
        } else if (state.status == Status.loading) {
          displayValue = "loading".tr();
        }
        return FilterFieldTile(
          label: "pay_way".tr(),
          value: displayValue,
          placeholder: "select_pay_way".tr(),
          onTap: onTap,
        );
      },
    );
  }
}

class BillSourceFilterField extends StatelessWidget {
  final VoidCallback onTap;

  const BillSourceFilterField({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BillSourcesBloc, BillSourcesState>(
      builder: (context, state) {
        String displayValue = "";
        if (state.status == Status.success &&
            state.selectedBillSource != null) {
          displayValue = _isArabic(context)
              ? state.selectedBillSource!.arName
              : state.selectedBillSource!.latinName;
        }
        return FilterFieldTile(
          label: "report_source".tr(),
          value: displayValue,
          placeholder: "select_bill_source".tr(),
          onTap: onTap,
        );
      },
    );
  }
}
