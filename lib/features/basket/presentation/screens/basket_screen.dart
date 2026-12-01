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

  void _checkAuthentication() {
    final customerModel = getIt<IUserCache>().getUserModel();

    if (customerModel != null) {
      context.read<BasketBloc>().add(const FetchBasketItems());
    } else {
      if (mounted) {
        showCustomSnackBar(
          context,
          'please_log_in_to_manage_cart'.tr(),
          type: AppSnackBarType.warning,
        );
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
        backgroundColor: context.isDarkMode
            ? AppColors.black
            : AppColors.mainAppColor,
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
          return const BasketContent();
        },
      ),
    );
  }
}
