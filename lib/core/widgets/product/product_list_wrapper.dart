import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/models/item_model.dart';

import '../../../features/basket/basket_imports.dart';
import '../../utils/helper.dart';
import '../../di/services_imports.dart';
import '../custom_snack_bar.dart';

class ProductListWrapper extends StatelessWidget {
  final Widget child;

  const ProductListWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<AddToBasketBloc>()),
        BlocProvider.value(value: getIt<BasketBloc>()),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<AddToBasketBloc, BaseState<void>>(
            listener: (context, state) {
              if (state.status == Status.success &&
                  state.metadata['action'] == 'add') {
                showCustomSnackBar(
                  context,
                  'added_to_cart'.tr(),
                  type: AppSnackBarType.success,
                );
                getIt<BasketBloc>().add(const FetchBasketItems());
              }
            },
          ),
          BlocListener<BasketBloc, BaseState<ItemModel>>(
            listener: (context, state) {
              if (state.status == Status.success &&
                  state.metadata['action'] == 'add') {
                showCustomSnackBar(
                  context,
                  'added_to_cart'.tr(),
                  type: AppSnackBarType.success,
                );
                getIt<BasketBloc>().add(const FetchBasketItems());
              }
            },
          ),
        ],
        child: child,
      ),
    );
  }
}
