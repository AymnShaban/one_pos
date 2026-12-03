part of '../../basket_imports.dart';

class BasketLinesSliver extends StatelessWidget {
  const BasketLinesSliver({super.key});

  static Widget _box(Widget child) =>
      SliverToBoxAdapter(child: Column(children: [child]));

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BasketBloc, BaseState<ItemModel>>(
      buildWhen: (previous, current) =>
          current.status != previous.status || current.items != previous.items,
      builder: (context, state) {
        if (state.status == Status.loading && state.items.isEmpty) {
          return _box(const AppLoadingView());
        }
        final items = state.items;
        if (items.isEmpty) {
          return _box(
            AppEmptyView(
              title: 'cart_is_empty'.tr(),
              icon: Icons.shopping_cart_outlined,
            ),
          );
        }
        final bloc = context.read<BasketBloc>();
        return SliverMainAxisGroup(
          slivers: [
            _box(const BasketTableHeader()),
            SliverList.builder(
              itemCount: items.length,
              itemBuilder: (context, index) => ProductBasketItem(
                key: ProductBasketItem.lineKey(items[index]),
                item: items[index],
                bloc: bloc,
              ),
            ),
          ],
        );
      },
    );
  }
}
