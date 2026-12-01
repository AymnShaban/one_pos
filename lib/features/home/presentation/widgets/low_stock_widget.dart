part of '../../home_imports.dart';

class LowStockWidget extends StatelessWidget {
  final int top;

  const LowStockWidget({super.key, this.top = 5});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LowStockBloc, BaseState<List<LowStockItemModel>>>(
      builder: (context, state) {
        if (state.status == Status.loading) {
          return const SizedBox.shrink();
        }

        if (state.status == Status.failure) {
          return HomeSectionErrorCard(
            title: 'low_stock'.tr(),
            message: state.errorMessage ?? 'error_loading'.tr(),
            accentColor: HomeSectionPalette.lowStockAccent,
            onRetry: () =>
                context.read<LowStockBloc>().add(LoadLowStockItems(top: top)),
          );
        }

        final items = state.data;
        if (items == null || items.isEmpty) {
          return HomeSectionEmptyCard(
            title: 'low_stock'.tr(),
            message: 'no_low_stock'.tr(),
            icon: Icons.inventory,
            accentColor: HomeSectionPalette.lowStockAccent,
          );
        }

        return HomeCollapsibleList(
          title: 'low_stock'.tr(),
          itemCount: items.length,
          accentColor: HomeSectionPalette.lowStockAccent,
          chipLabel: 'home.items_count'.tr(args: ['${items.length}']),
          chipBackground: AppColors.amberBg,
          chipForeground: HomeSectionPalette.amberText,
          footer: const LowStockLegend(),
          itemBuilder: (context, index) => LowStockItemTile(item: items[index]),
        );
      },
    );
  }
}
