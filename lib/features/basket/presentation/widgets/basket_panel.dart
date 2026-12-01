part of '../../basket_imports.dart';

class BasketContent extends StatelessWidget {
  const BasketContent({
    super.key,
    this.provideBasketBlocs = true,
    this.keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.manual,
  });

  final bool provideBasketBlocs;

  final ScrollViewKeyboardDismissBehavior keyboardDismissBehavior;

  (int, int)? _parseCreatedInvoice(String? successData) =>
      NewInvoiceDataSourceImpl.parseCreatedInvoice(successData);

  Widget _maybeWrap(Widget child) =>
      provideBasketBlocs ? ProductListWrapper(child: child) : child;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      keyboardDismissBehavior: keyboardDismissBehavior,
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: 12.ch)),
        _maybeWrap(const BasketLinesSliver()),
        SliverToBoxAdapter(child: _footer(context)),
      ],
    );
  }

  Widget _footer(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 10.ch),
        const BasketPosSummary(),
        SizedBox(height: 10.ch),
        BlocListener<NewInvoiceBloc, NewInvoiceState>(
          listenWhen: (prev, curr) => prev.submitStatus != curr.submitStatus,
          listener: (context, state) {
            if (state.submitStatus == Status.success) {
              showCustomSnackBar(
                context,
                'invoice_created_successfully'.tr(),
                type: AppSnackBarType.success,
              );
              context.read<BasketBloc>().add(const ClearBasket());
              final ids = _parseCreatedInvoice(state.successData);
              Navigator.popUntil(context, (r) => r.isFirst);
              if (ids != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => InvoiceDetailsScreen(
                      invoiceId: ids.$1,
                      invoiceNo: ids.$2,
                    ),
                  ),
                );
              }
            } else if (state.submitStatus == Status.failure &&
                state.errorMessage ==
                    NewInvoiceDataSourceImpl.unknownResultKey) {
              AppDialog.info(
                context,
                title: 'write_result_unknown_title'.tr(),
                message: NewInvoiceDataSourceImpl.unknownResultKey.tr(),
                icon: Icons.help_outline_rounded,
                iconColor: AppColors.amber,
              );
            } else if (state.submitStatus == Status.failure) {
              showCustomSnackBar(
                context,
                (state.errorMessage ?? 'error').tr(),
                type: AppSnackBarType.error,
              );
            }
          },
          child: const SizedBox.shrink(),
        ),
        BlocListener<BasketBloc, BaseState<ItemModel>>(
          listenWhen: (_, s) => s.metadata['action'] == 'edit_denied',
          listener: (context, state) => showCustomSnackBar(
            context,
            'pricing_not_allowed'.tr(),
            type: AppSnackBarType.warning,
          ),
          child: const SizedBox.shrink(),
        ),
        SizedBox(height: 40.ch),
      ],
    );
  }
}

class BasketPanel extends StatelessWidget {
  const BasketPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: AppColors.mainAppColor,
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
            child: Row(
              children: [
                Icon(Icons.shopping_basket_rounded, color: AppColors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'basket_details'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.titleMedium.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'basket.refresh'.tr(),
                  icon: Icon(Icons.refresh, color: AppColors.white),
                  onPressed: () =>
                      context.read<BasketBloc>().add(const FetchBasketItems()),
                ),
              ],
            ),
          ),
          const Expanded(
            child: BasketContent(
              provideBasketBlocs: false,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            ),
          ),
        ],
      ),
    );
  }
}
