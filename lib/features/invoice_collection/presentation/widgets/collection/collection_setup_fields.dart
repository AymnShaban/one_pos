part of '../../../invoice_collection_imports.dart';

class CollectionBranchField extends StatelessWidget {
  const CollectionBranchField({super.key});

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    return BlocConsumer<SalesBranchBloc, BaseState<BranchModel>>(
      listenWhen: (p, c) =>
          p.status != Status.success && c.status == Status.success,
      listener: (context, bs) {
        final id = context.read<SalesBranchBloc>().selectedId;
        if (id != 0) {
          context.read<InvoiceCollectionBloc>().add(
            CollectionBranchChanged(id),
          );
        }
      },
      builder: (context, bs) {
        if (bs.status == Status.loading) return const CollectionLoadingField();
        final branchBloc = context.read<SalesBranchBloc>();
        return CollectionDropdown<BranchModel>(
          value: branchBloc.selectedBranch,
          hint: 'invoice_collection.select_branch'.tr(),
          items: bs.items,
          labelOf: (b) => isAr ? b.branchArName : b.branchEnName,
          onChanged: (v) {
            if (v == null) return;
            branchBloc.add(SelectBranchById(v.branchId));
            context.read<InvoiceCollectionBloc>().add(
              CollectionBranchChanged(v.branchId),
            );
          },
        );
      },
    );
  }
}

class CollectionPayWayField extends StatelessWidget {
  const CollectionPayWayField({super.key});

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    return BlocBuilder<InvoiceCollectionBloc, InvoiceCollectionState>(
      buildWhen: (p, c) =>
          p.payWaysStatus != c.payWaysStatus ||
          p.payWays != c.payWays ||
          p.selectedCodePw != c.selectedCodePw,
      builder: (context, state) {
        if (state.payWaysStatus == Status.loading) {
          return const CollectionLoadingField();
        }
        return CollectionDropdown<Map<String, dynamic>>(
          value: state.selectedPayWay,
          hint: 'invoice_collection.payment_method'.tr(),
          items: state.payWays,
          labelOf: (p) => isAr ? p['Name_PW'] ?? '' : p['EName_PW'] ?? '',
          onChanged: (v) {
            final code = (v?['Code_PW'] as num?)?.toInt();
            if (code == null) return;
            context.read<InvoiceCollectionBloc>().add(
              CollectionPayWayChanged(code),
            );
          },
        );
      },
    );
  }
}

class CollectionCurrencyField extends StatelessWidget {
  const CollectionCurrencyField({super.key});

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    return BlocBuilder<InvoiceCollectionBloc, InvoiceCollectionState>(
      buildWhen: (p, c) =>
          p.currenciesStatus != c.currenciesStatus ||
          p.currencies != c.currencies ||
          p.selectedCurrencyId != c.selectedCurrencyId,
      builder: (context, state) {
        if (state.currenciesStatus == Status.loading) {
          return const CollectionLoadingField();
        }
        return CollectionDropdown<Map<String, dynamic>>(
          value: state.selectedCurrency,
          hint: 'invoice_collection.currency'.tr(),
          items: state.currencies,
          labelOf: (c) =>
              isAr ? c['CurrencyName'] ?? '' : c['CurrencyEName'] ?? '',
          onChanged: (v) {
            if (v == null) return;
            context.read<InvoiceCollectionBloc>().add(
              CollectionCurrencyChanged(
                currencyId: v['CurrencyID'] as int,
                rate: (v['Rate'] as num).toDouble(),
              ),
            );
          },
        );
      },
    );
  }
}

class CollectionBondTypeField extends StatelessWidget {
  const CollectionBondTypeField({super.key});

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    return BlocBuilder<InvoiceCollectionBloc, InvoiceCollectionState>(
      buildWhen: (p, c) =>
          p.bondTypesStatus != c.bondTypesStatus ||
          p.bondTypes != c.bondTypes ||
          p.selectedVoucherType != c.selectedVoucherType,
      builder: (context, state) {
        if (state.bondTypesStatus == Status.loading) {
          return const CollectionLoadingField();
        }
        return CollectionDropdown<BondTypeModel>(
          value: state.selectedBondType,
          hint: 'invoice_collection.type_of_receipt'.tr(),
          items: state.bondTypes,
          labelOf: (b) => isAr ? b.arabicName : b.englishName,
          onChanged: (v) {
            if (v == null) return;
            context.read<InvoiceCollectionBloc>().add(
              CollectionBondTypeChanged(
                voucherType: v.voucherType,
                bankName: v.customerName ?? v.arabicName,
              ),
            );
          },
        );
      },
    );
  }
}

class CollectionStateHintField<T> extends StatelessWidget {
  final T Function(InvoiceCollectionState state) select;
  final TextEditingController? controller;

  const CollectionStateHintField({
    super.key,
    required this.select,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<InvoiceCollectionBloc, InvoiceCollectionState, T>(
      selector: select,
      builder: (context, value) => CollectionTextField(
        controller: controller,
        readOnly: true,
        hint: value.toString(),
      ),
    );
  }
}
