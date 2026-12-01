import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/utils/helper.dart';

import '../../../../core/models/item_model.dart';
import '../../../../core/widgets/state_views/state_views.dart';
import '../../../sales/sales_imports.dart' show LoadMoreListener;
import '../manager/stock_items_bloc/stock_items_bloc.dart';
import 'stock_catalog_item_row.dart';

class StockItemsList extends StatelessWidget {
  final ValueChanged<String> onItemSelected;

  const StockItemsList({super.key, required this.onItemSelected});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StockItemsBloc, BaseState<ItemModel>>(
      builder: (context, state) {
        final bloc = context.read<StockItemsBloc>();
        if (state.isInitial || state.isLoading) {
          return const AppLoadingView();
        }
        if (state.isFailure) {
          return AppErrorView(
            message: state.errorMessage ?? 'error'.tr(),
            retryLabel: 'stock_taking.retry'.tr(),
            onRetry: () => bloc.add(const StockItemsRequested()),
          );
        }
        if (state.items.isEmpty) {
          return AppEmptyView(
            title: 'no_products'.tr(),
            icon: Icons.inventory_2_outlined,
          );
        }
        final items = state.items;
        final hasFooter = state.isLoadingMore || state.hasLoadMoreError;
        return LoadMoreListener(
          onLoadMore: () => bloc.add(const StockItemsNextPageRequested()),
          child: ListView.builder(
            key: const PageStorageKey('stock_items_list'),
            padding: EdgeInsets.symmetric(vertical: 8.h),
            itemCount: items.length + (hasFooter ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= items.length) {
                return _ListFooter(
                  isError: state.hasLoadMoreError,
                  onRetry: () =>
                      bloc.add(const StockItemsNextPageRequested(retry: true)),
                );
              }
              final item = items[index];
              final barcode = item.barCode.trim();
              return StockCatalogItemRow(
                key: ValueKey((item.productId, item.barCode)),
                item: item,
                onTap: barcode.isEmpty ? null : () => onItemSelected(barcode),
              );
            },
          ),
        );
      },
    );
  }
}

class _ListFooter extends StatelessWidget {
  final bool isError;
  final VoidCallback onRetry;

  const _ListFooter({required this.isError, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    if (!isError) return AppLoadingView(padding: EdgeInsets.all(16.h));
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: TextButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded),
        label: Text('stock_taking.retry'.tr()),
      ),
    );
  }
}
