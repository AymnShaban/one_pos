import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/utils/helper.dart';

import '../../../../core/di/services_imports.dart';
import '../../../../core/widgets/filters/segmented_filter.dart';
import '../manager/invoice_bloc/invoice_bloc.dart';
import '../manager/stock_items_bloc/stock_items_bloc.dart';
import 'stock_items_list.dart';
import 'stock_taking_sections.dart';

class StockProductsTabs extends StatelessWidget {
  final bool Function(String barcode) onItemSelected;

  const StockProductsTabs({super.key, required this.onItemSelected});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StockItemsBloc>(
      create: (_) => getIt<StockItemsBloc>()..add(const StockItemsRequested()),
      child: _StockProductsTabsView(onItemSelected: onItemSelected),
    );
  }
}

class _StockProductsTabsView extends StatefulWidget {
  final bool Function(String barcode) onItemSelected;

  const _StockProductsTabsView({required this.onItemSelected});

  @override
  State<_StockProductsTabsView> createState() => _StockProductsTabsViewState();
}

class _StockProductsTabsViewState extends State<_StockProductsTabsView> {
  static const int _itemsTab = 0;
  static const int _countedTab = 1;

  int _index = _itemsTab;
  bool _addedFromList = false;

  void _onItemSelected(String barcode) {
    if (widget.onItemSelected(barcode)) _addedFromList = true;
  }

  void _onProductAdded(BuildContext context, InvoiceState state) {
    final fromList = _addedFromList;
    _addedFromList = false;
    if (fromList || state is! InvoiceLoaded || _index == _countedTab) return;
    setState(() => _index = _countedTab);
  }

  @override
  Widget build(BuildContext context) {
    final invoiceBloc = context.read<InvoiceBloc>();
    return BlocListener<InvoiceBloc, InvoiceState>(
      listenWhen: (prev, curr) =>
          prev is InvoiceSearching && curr is! InvoiceSearching,
      listener: _onProductAdded,
      child: Column(
        children: [
          BlocSelector<InvoiceBloc, InvoiceState, int>(
            selector: (state) => state is InvoiceLoaded
                ? state.products.length
                : invoiceBloc.products.length,
            builder: (context, count) => SegmentedFilter(
              options: [
                'stock_taking.all_items'.tr(),
                '${'stock_taking.counted_items'.tr()} ($count)',
              ],
              selectedIndex: _index,
              onChanged: (i) => setState(() => _index = i),
            ),
          ),
          SizedBox(height: 8.h),
          Expanded(
            child: IndexedStack(
              index: _index,
              children: [
                StockItemsList(onItemSelected: _onItemSelected),
                const StockProductsSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
