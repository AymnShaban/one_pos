part of '../../home_imports.dart';

class TopSellingWidget extends StatelessWidget {
  final int top;

  const TopSellingWidget({super.key, this.top = 5});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TopSellingBloc, BaseState<List<TopSellingItemModel>>>(
      builder: (context, state) {
        if (state.status == Status.loading) {
          return const SizedBox.shrink();
        }

        if (state.status == Status.failure) {
          return HomeSectionErrorCard(
            title: 'top_selling'.tr(),
            message: state.errorMessage ?? 'error_loading'.tr(),
            onRetry: () => context.read<TopSellingBloc>().add(
              LoadTopSellingItems(top: top),
            ),
          );
        }

        final items = state.data ?? const <TopSellingItemModel>[];
        final maxQty = items.fold<double>(
          0,
          (m, e) => e.totalQty > m ? e.totalQty : m,
        );
        return HomeCollapsibleList(
          title: 'top_selling'.tr(),
          itemCount: items.length,
          chipLabel: 'home.top_items_count'.tr(args: ['${items.length}']),
          itemBuilder: (context, index) => TopSellingItemTile(
            item: items[index],
            rank: index,
            maxQty: maxQty,
          ),
        );
      },
    );
  }
}
