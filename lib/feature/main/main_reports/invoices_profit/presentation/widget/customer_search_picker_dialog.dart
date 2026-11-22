import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/widgets/state_views/state_views.dart';
import '../../invoice_profit_imports.dart';
import 'lookup_picker_dialog.dart';

void showCustomerSearchPicker(
  BuildContext context, {
  required TextEditingController searchController,
  required ValueChanged<int> onSelected,
}) {
  final bloc = context.read<CustomersBloc>();
  final state = bloc.state;
  if (state.status != Status.success || state.customers.isEmpty) {
    showNoDataSnackBar(context);
    return;
  }
  showDialog(
    context: context,
    builder: (_) => CustomerSearchPickerDialog(
      bloc: bloc,
      searchController: searchController,
      onSelected: onSelected,
    ),
  );
}

class CustomerSearchPickerDialog extends StatelessWidget {
  final CustomersBloc bloc;
  final TextEditingController searchController;
  final ValueChanged<int> onSelected;

  const CustomerSearchPickerDialog({
    super.key,
    required this.bloc,
    required this.searchController,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      titlePadding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 12.h),
      contentPadding: EdgeInsets.zero,
      title: Text(
        "select_client".tr(),
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.textDark,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: 350.h,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Container(
                height: 44.h,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: AppColors.mainAppColor),
                ),
                child: TextField(
                  controller: searchController,
                  autofocus: true,
                  style: AppTextTheme.captionBold,
                  decoration: InputDecoration(
                    hintText: "search".tr(),
                    border: InputBorder.none,
                    hintStyle: AppTextTheme.caption,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (value) => bloc.add(
                    LoadCustomers(search: value.isNotEmpty ? value : null),
                  ),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<CustomersBloc, CustomersState>(
                bloc: bloc,
                builder: (context, state) {
                  if (state.status == Status.loading) {
                    return const AppLoadingView();
                  }
                  return ListView.separated(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    itemCount: state.customers.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1.h,
                      color: const Color(0xFFEEF1F7),
                    ),
                    itemBuilder: (context, index) {
                      final item = state.customers[index];
                      return CustomerPickerTile(
                        customer: item,
                        isSelected: state.selectedCustomerId == item.acID,
                        onTap: () {
                          bloc.add(SelectCustomer(customerId: item.acID));
                          onSelected(item.acID);
                          Navigator.of(context).pop();
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            "cancel".tr(),
            style: TextStyle(fontSize: 14.sp, color: AppColors.textMuted),
          ),
        ),
      ],
      actionsPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
    );
  }
}

class CustomerPickerTile extends StatelessWidget {
  final CustomerModel customer;
  final bool isSelected;
  final VoidCallback onTap;

  const CustomerPickerTile({
    super.key,
    required this.customer,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
        title: Text(
          context.locale.languageCode == 'ar'
              ? customer.acName
              : customer.acEName,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? AppColors.brand : AppColors.textDark,
          ),
        ),
        subtitle: Text(
          customer.acCode,
          style: TextStyle(fontSize: 12.sp, color: AppColors.textMuted),
        ),
        trailing: isSelected ? const SelectedIcon() : null,
        onTap: onTap,
      ),
    );
  }
}
