import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/features/main_reports/shared/shared_imports.dart';

import 'report_lookup_filter_field.dart';

class ReportProductFilterField extends StatelessWidget {
  const ReportProductFilterField({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.onClear,
  });

  final ProductModel? selected;
  final ValueChanged<ProductModel> onSelected;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsBloc, BaseState<List<ProductModel>>>(
      builder: (context, state) => ReportLookupStateSwitcher(
        status: state.status,
        errorMessage: state.errorMessage ?? 'error_loading_products'.tr(),
        onRetry: () => context.read<ProductsBloc>().add(const LoadProducts()),
        builder: (_) => ReportLookupFilterField<ProductModel>(
          items: state.data ?? const [],
          nameOf: (item) => item.mtName,
          selected: selected,
          label: 'product'.tr(),
          placeholder: 'select_product'.tr(),
          searchHint: 'search_products'.tr(),
          icon: Icons.inventory,
          onSelected: onSelected,
          onClear: onClear,
        ),
      ),
    );
  }
}

class ReportGroupFilterField extends StatelessWidget {
  const ReportGroupFilterField({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.onClear,
  });

  final GroupModel? selected;
  final ValueChanged<GroupModel> onSelected;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GroupsBloc, BaseState<List<GroupModel>>>(
      builder: (context, state) => ReportLookupStateSwitcher(
        status: state.status,
        errorMessage: state.errorMessage ?? 'error_loading_groups'.tr(),
        onRetry: () => context.read<GroupsBloc>().add(const LoadGroups()),
        builder: (_) => ReportLookupFilterField<GroupModel>(
          items: state.data ?? const [],
          nameOf: (item) => item.groupName,
          selected: selected,
          label: 'group'.tr(),
          placeholder: 'select_group'.tr(),
          searchHint: 'search_groups'.tr(),
          icon: Icons.folder,
          onSelected: onSelected,
          onClear: onClear,
        ),
      ),
    );
  }
}

class ReportStoreFilterField extends StatelessWidget {
  const ReportStoreFilterField({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.onClear,
  });

  final StoreModel? selected;
  final ValueChanged<StoreModel> onSelected;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StoresBloc, BaseState<List<StoreModel>>>(
      builder: (context, state) => ReportLookupStateSwitcher(
        status: state.status,
        errorMessage: state.errorMessage ?? 'error_loading_stores'.tr(),
        onRetry: () => context.read<StoresBloc>().add(const LoadStores()),
        builder: (_) => ReportLookupFilterField<StoreModel>(
          items: state.data ?? const [],
          nameOf: (item) => item.branchName,
          selected: selected,
          label: 'store'.tr(),
          placeholder: 'select_store'.tr(),
          searchHint: 'search_stores'.tr(),
          icon: Icons.storefront,
          onSelected: onSelected,
          onClear: onClear,
        ),
      ),
    );
  }
}

class ReportCostCenterFilterField extends StatelessWidget {
  const ReportCostCenterFilterField({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.onClear,
  });

  final CostCenterModel? selected;
  final ValueChanged<CostCenterModel> onSelected;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CostCentersBloc, CostCentersState>(
      builder: (context, state) => ReportLookupStateSwitcher(
        status: state.status,
        errorMessage: state.errorMessage ?? 'error_loading_cost_centers'.tr(),
        onRetry: () =>
            context.read<CostCentersBloc>().add(const LoadCostCenters()),
        builder: (_) => ReportLookupFilterField<CostCenterModel>(
          items: state.costCenters,
          nameOf: (item) => item.coName,
          selected: selected,
          label: 'cost_center'.tr(),
          placeholder: 'select_cost_center'.tr(),
          searchHint: 'search_cost_centers'.tr(),
          icon: Icons.account_balance,
          onSelected: onSelected,
          onClear: onClear,
        ),
      ),
    );
  }
}

class ReportCurrencyFilterField extends StatelessWidget {
  const ReportCurrencyFilterField({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.onClear,
  });

  final CurrencyModel? selected;
  final ValueChanged<CurrencyModel> onSelected;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CurrenciesBloc, CurrenciesState>(
      builder: (context, state) => ReportLookupStateSwitcher(
        status: state.status,
        errorMessage: state.errorMessage ?? 'error_loading_currencies'.tr(),
        onRetry: () =>
            context.read<CurrenciesBloc>().add(const LoadCurrencies()),
        builder: (_) => ReportLookupFilterField<CurrencyModel>(
          items: state.currencies,
          nameOf: (item) => item.currencyName,
          selected: selected,
          label: 'currency'.tr(),
          placeholder: 'select_currency'.tr(),
          searchHint: 'search_currencies'.tr(),
          icon: Icons.attach_money,
          onSelected: onSelected,
          onClear: onClear,
        ),
      ),
    );
  }
}
