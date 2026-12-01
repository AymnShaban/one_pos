import 'package:one_pos/core/utils/helper.dart';

import '../manager/invoice_bloc/invoice_bloc.dart';
import '../manager/stock_bloc/stock_bloc.dart';
import 'action_buttons.dart';
import 'invoice_summary.dart';
import 'invoice_table.dart';

class StockSearchProgressBar extends StatelessWidget {
  const StockSearchProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InvoiceBloc, InvoiceState>(
      buildWhen: (prev, curr) =>
          prev is InvoiceSearching || curr is InvoiceSearching,
      builder: (context, state) {
        return SizedBox(
          height: 2.h,
          child: state is InvoiceSearching
              ? const LinearProgressIndicator(minHeight: 2)
              : null,
        );
      },
    );
  }
}

class StockProductsSection extends StatelessWidget {
  const StockProductsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InvoiceBloc, InvoiceState>(
      builder: (context, state) {
        final bloc = context.read<InvoiceBloc>();
        final products = state is InvoiceLoaded
            ? state.products
            : bloc.products;

        return InvoiceTable(
          products: products,
          newestFirst: true,
          onDeleteProduct: (id) => bloc.add(InvoiceProductRemoved(id)),
          onRealQuantityChanged: (id, quantity) =>
              bloc.add(InvoiceRealQuantityUpdated(id, quantity)),
        );
      },
    );
  }
}

class StockSummarySection extends StatelessWidget {
  const StockSummarySection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<InvoiceBloc, InvoiceState, (int, double)>(
      selector: (state) => state is InvoiceLoaded
          ? (state.totalItems, state.totalQuantity.toDouble())
          : (0, 0.0),
      builder: (context, totals) =>
          InvoiceSummary(itemCount: totals.$1, totalQuantity: totals.$2),
    );
  }
}

Future<void> commitPendingEdits() async {
  FocusManager.instance.primaryFocus?.unfocus();
  await Future<void>.delayed(Duration.zero);
}

class StockActionsSection extends StatelessWidget {
  final VoidCallback onSavePressed;
  final VoidCallback onClearPressed;

  const StockActionsSection({
    super.key,
    required this.onSavePressed,
    required this.onClearPressed,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<StockBloc, StockState, bool>(
      selector: (state) => state.addStockState.status == Status.loading,
      builder: (context, isSaving) {
        return BlocSelector<InvoiceBloc, InvoiceState, bool>(
          selector: (state) => state is InvoiceExporting,
          builder: (context, isExporting) {
            return ActionButtons(
              isSaving: isSaving,
              isExporting: isExporting,
              onSavePressed: onSavePressed,
              onExportPressed: () async {
                final bloc = context.read<InvoiceBloc>();
                await commitPendingEdits();
                bloc.add(const InvoiceExportRequested());
              },
              onClearPressed: onClearPressed,
            );
          },
        );
      },
    );
  }
}
