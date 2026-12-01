part of '../../sales_imports.dart';

class SalesSetupBar extends StatelessWidget {
  const SalesSetupBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.whiteColor,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Expanded(child: SalesPatternField()),
          SizedBox(width: 8.w),
          const Expanded(child: SalesCurrencyField()),
          SizedBox(width: 8.w),
          const Expanded(child: SalesBranchField()),
        ],
      ),
    );
  }
}

class SalesPatternField extends StatelessWidget {
  const SalesPatternField({super.key});

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    return BlocBuilder<InvoiceSetupBloc, InvoiceSetupState>(
      buildWhen: (prev, curr) =>
          prev.patternsStatus != curr.patternsStatus ||
          prev.patterns != curr.patterns ||
          prev.selectedPatternId != curr.selectedPatternId,
      builder: (context, state) {
        final bloc = context.read<InvoiceSetupBloc>();
        return SalesSelector(
          label: 'new_invoice.pattern'.tr(),
          status: state.patternsStatus,
          isEmpty: state.patterns.isEmpty,
          onRetry: () => bloc.add(const LoadInvoiceSetupData(branchId: 0)),
          child: SalesDropdown<InvoicePatternModel>(
            value: state.selectedPattern,
            hint: 'new_invoice.pattern'.tr(),
            items: state.patterns,
            labelOf: (p) => isAr ? p.patternArName : p.patternEnName,
            onChanged: (p) {
              if (p != null) bloc.add(SelectPattern(p.patternId));
            },
          ),
        );
      },
    );
  }
}

class SalesCurrencyField extends StatelessWidget {
  const SalesCurrencyField({super.key});

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    return BlocBuilder<InvoiceSetupBloc, InvoiceSetupState>(
      buildWhen: (prev, curr) =>
          prev.currenciesStatus != curr.currenciesStatus ||
          prev.currencies != curr.currencies ||
          prev.selectedCurrencyId != curr.selectedCurrencyId,
      builder: (context, state) {
        final bloc = context.read<InvoiceSetupBloc>();
        return SalesSelector(
          label: 'new_invoice.currency'.tr(),
          status: state.currenciesStatus,
          isEmpty: state.currencies.isEmpty,
          onRetry: () => bloc.add(const LoadInvoiceSetupData(branchId: 0)),
          child: SalesDropdown<CurrencyModel>(
            value: state.selectedCurrency,
            hint: 'new_invoice.currency'.tr(),
            items: state.currencies,
            labelOf: (c) => isAr ? c.currencyArName : c.currencyEnName,
            onChanged: (c) {
              if (c != null) {
                bloc.add(
                  SelectCurrency(currencyId: c.currencyId, rate: c.rate),
                );
              }
            },
          ),
        );
      },
    );
  }
}

class SalesBranchField extends StatelessWidget {
  const SalesBranchField({super.key});

  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    return BlocBuilder<SalesBranchBloc, BaseState<BranchModel>>(
      builder: (context, bs) {
        final branchBloc = context.read<SalesBranchBloc>();
        return SalesSelector(
          label: 'new_invoice.branch'.tr(),
          status: bs.status,
          isEmpty: bs.items.isEmpty,
          onRetry: () => branchBloc.add(const LoadBranches()),
          child: SalesDropdown<BranchModel>(
            value: branchBloc.selectedBranch,
            hint: 'new_invoice.branch'.tr(),
            items: bs.items,
            labelOf: (b) => isAr ? b.branchArName : b.branchEnName,
            onChanged: (b) {
              if (b != null) {
                branchBloc.add(SelectBranchById(b.branchId));
                context.read<InvoiceSetupBloc>().add(
                  LoadPatternsByBranch(branchId: b.branchId),
                );
                context.read<SalesBloc>().add(const ReloadProducts());
              }
            },
          ),
        );
      },
    );
  }
}
