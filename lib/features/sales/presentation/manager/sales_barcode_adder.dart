part of '../../sales_imports.dart';

typedef SalesBarcodeFeedback = ({String message, AppSnackBarType type});

class SalesBarcodeAdder {
  const SalesBarcodeAdder._();

  static Future<SalesBarcodeFeedback?> add(String barcode) async {
    final customer = getIt<IUserCache>().getUserModel();
    if (customer == null) {
      return (
        message: 'please_log_in_to_add_to_cart'.tr(),
        type: AppSnackBarType.warning,
      );
    }

    final result = await getIt<ProductSearchDataSource>().searchByBarcode(
      barcode,
    );
    return result.fold(
      (failure) => (message: failure.message, type: AppSnackBarType.error),
      (items) {
        if (items.isEmpty) {
          return (
            message: 'product_not_found'.tr(),
            type: AppSnackBarType.warning,
          );
        }
        final item = items.first;
        getIt<AddToBasketBloc>().add(
          AddToBasket(
            AddToBasketRequest(
              customerID: customer.id,
              productID: item.productId,
              productBarcode: item.barCode,
              item: item,
            ),
          ),
        );
        return null;
      },
    );
  }
}
