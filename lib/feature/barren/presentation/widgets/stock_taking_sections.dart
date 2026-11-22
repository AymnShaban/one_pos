import 'package:one_pos/core/helper/helper.dart';

import '../cubit/invoice_cubit.dart';
import '../cubit/invoice_state.dart';
import '../cubit/stock_cubit/stock_cubit.dart';
import '../cubit/stock_cubit/stock_state.dart';
import 'action_buttons.dart';
import 'invoice_summary.dart';
import 'invoice_table.dart';

class StockSearchProgressBar extends StatelessWidget {
  const StockSearchProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InvoiceCubit, InvoiceState>(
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
    return BlocBuilder<InvoiceCubit, InvoiceState>(
      builder: (context, state) {
        final cubit = context.read<InvoiceCubit>();
        final products =
            state is InvoiceLoaded ? state.products : cubit.products;

        return InvoiceTable(
          products: products,
          newestFirst: true,
          onDeleteProduct: cubit.removeProduct,
          onRealQuantityChanged: cubit.updateRealQuantity,
        );
      },
    );
  }
}

class StockSummarySection extends StatelessWidget {
  const StockSummarySection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<InvoiceCubit, InvoiceState, (int, double)>(
      selector: (state) => state is InvoiceLoaded
          ? (state.totalItems, state.totalQuantity.toDouble())
          : (0, 0.0),
      builder: (context, totals) => InvoiceSummary(
        itemCount: totals.$1,
        totalQuantity: totals.$2,
      ),
    );
  }
}

/// Removes focus from any quantity field being edited and lets its
/// focus-loss handler commit the value (POS-013).
Future<void> commitPendingEdits() async {
  FocusManager.instance.primaryFocus?.unfocus();
  // Focus changes are delivered in a microtask; let them run.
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
    return BlocSelector<StockCubit, StockState, bool>(
      selector: (state) => state.addStockState.status == Status.loading,
      builder: (context, isSaving) {
        return BlocSelector<InvoiceCubit, InvoiceState, bool>(
          selector: (state) => state is InvoiceExporting,
          builder: (context, isExporting) {
            return ActionButtons(
              isSaving: isSaving,
              isExporting: isExporting,
              onSavePressed: onSavePressed,
              onExportPressed: () async {
                // POS-013: commit a quantity still being typed (rows commit
                // on focus loss) before exporting.
                final cubit = context.read<InvoiceCubit>();
                await commitPendingEdits();
                await cubit.exportToExcel();
              },
              onClearPressed: onClearPressed,
            );
          },
        );
      },
    );
  }
}
