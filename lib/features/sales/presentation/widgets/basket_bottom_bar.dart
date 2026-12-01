part of '../../sales_imports.dart';

Future<void> openBasketScreen(BuildContext context) {
  final setupBloc = context.read<InvoiceSetupBloc>();
  final branchBloc = context.read<SalesBranchBloc>();
  return GuardedNavigation.push<void>(
    context,
    BasketScreen,
    MaterialPageRoute(
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: getIt<BasketBloc>()),
          BlocProvider.value(value: setupBloc),
          BlocProvider.value(value: branchBloc),
          BlocProvider(create: (_) => getIt<NewInvoiceBloc>()),
        ],
        child: const BasketScreen(),
      ),
    ),
  );
}

class BasketBottomBar extends StatelessWidget {
  const BasketBottomBar({super.key});

  static String _currencyLabel(BuildContext context) {
    final currency = context.select<InvoiceSetupBloc, CurrencyModel?>(
      (bloc) => bloc.state.selectedCurrency,
    );
    if (currency == null) return 'EGP'.tr();
    if (currency.currencySymbol.isNotEmpty) return currency.currencySymbol;
    final isArabic = context.isArabic;
    final name = isArabic ? currency.currencyArName : currency.currencyEnName;
    return name.isNotEmpty ? name : 'EGP'.tr();
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<BasketBloc, BaseState<ItemModel>, (int, double)>(
      selector: (state) =>
          (state.items.length, BasketCheckout.subtotal(state.items)),
      builder: (context, totals) {
        final (totalItems, totalPrice) = totals;
        if (totalItems == 0) {
          return const SizedBox.shrink();
        }

        return GestureDetector(
          onTap: () => openBasketScreen(context),
          child: Container(
            margin: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.mainAppColor, AppColors.tealAccentColor],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.mainAppColor.withValues(alpha: 0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.shopping_basket_rounded,
                        color: Colors.white,
                        size: 18.sp,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        '$totalItems',
                        style: AppTextTheme.body2Bold.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 16.w),

                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'your_basket'.tr(),
                        style: AppTextTheme.labelSmall.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      Text(
                        guardedPrice(
                          '${totalPrice.toStringAsFixed(2)} ${_currencyLabel(context)}',
                        ),
                        style: AppTextTheme.body1.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                Flexible(
                  child: Text(
                    'view_basket'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.labelMedium11Bold.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(width: 4.w),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white,
                  size: 14,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
