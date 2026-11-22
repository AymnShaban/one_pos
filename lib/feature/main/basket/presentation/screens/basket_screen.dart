part of '../../basket_imports.dart';

class BasketScreen extends StatefulWidget {
  const BasketScreen({super.key});

  @override
  State<BasketScreen> createState() => _BasketScreenState();
}

class _BasketScreenState extends State<BasketScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthentication();
    });
  }

  (int, int)? _parseCreatedInvoice(String? successData) =>
      NewInvoiceDataSourceImpl.parseCreatedInvoice(successData);

  void _checkAuthentication() {
    final customerModel = getIt<IUserCache>().getUserModel();

    if (customerModel != null) {
      context.read<BasketBloc>().add(const FetchBasketItems());
    } else {
      if (mounted) {
        showCustomSnackBar(context, 'please_log_in_to_manage_cart'.tr(), type: AppSnackBarType.warning);
        Navigator.pushReplacement(context, LoginScreen.route());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: context.isDarkMode ? Colors.white : AppColors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: context.isDarkMode ? AppColors.black : AppColors.mainAppColor,
        title: Text(
          'basket_details'.tr(),
          style: AppTextTheme.titleLarge.copyWith(color: AppColors.white),
        ),
        centerTitle: true,
      ),
      backgroundColor: context.isDarkMode ? AppColors.black : AppColors.white,
      body: PullToRefresh(
        topPadding: context.screenHeight * 0.06,
        onRefresh: () async {
          context.read<BasketBloc>().add(const FetchBasketItems());
        },
        builder: (controller) {
          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 12.h),
                ProductListWrapper(
                  child: BlocBuilder<BasketBloc, BaseState<ItemModel>>(
                    buildWhen: (previous, current) =>
                        current.status != previous.status ||
                        current.items != previous.items,
                    builder: (context, state) {
                      if (state.status == Status.loading) {
                        return const AppLoadingView();
                      }
                      final items = state.items;
                      if (items.isEmpty) {
                        return AppEmptyView(
                          title: 'cart_is_empty'.tr(),
                          icon: Icons.shopping_cart_outlined,
                        );
                      }
                      final bloc = context.read<BasketBloc>();
                      return Column(
                        children: [
                          const BasketTableHeader(),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            itemCount: items.length,
                            itemBuilder: (context, index) => ProductBasketItem(
                              item: items[index],
                              bloc: bloc,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                SizedBox(height: 10.h),

                const BasketPosSummary(),
                SizedBox(height: 10.h),
                BlocListener<NewInvoiceBloc, NewInvoiceState>(
                  listenWhen: (prev, curr) =>
                      prev.submitStatus != curr.submitStatus,
                  listener: (context, state) {
                    if (state.submitStatus == Status.success) {
                      showCustomSnackBar(
                        context,
                        'invoice_created_successfully'.tr(), type: AppSnackBarType.success);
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
                    } else if (state.submitStatus == Status.failure) {
                      showCustomSnackBar(
                        context,
                        (state.errorMessage ?? 'error').tr(), type: AppSnackBarType.error);
                    }
                  },
                  child: const SizedBox.shrink(),
                ),
                SizedBox(height: 40.h),
              ],
            ),
          );
        },
      ),
    );
  }
}