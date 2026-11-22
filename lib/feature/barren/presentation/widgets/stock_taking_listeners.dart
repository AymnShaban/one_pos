import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/helper/helper.dart';

import '../../../../core/extension/context_extension.dart';
import '../cubit/invoice_cubit.dart';
import '../cubit/invoice_state.dart';
import '../cubit/stock_cubit/stock_cubit.dart';
import '../cubit/stock_cubit/stock_state.dart';
import 'stock_taking_feedback.dart';

class StockTakingListeners extends StatelessWidget {
  final Widget child;
  final VoidCallback onStockSaved;

  const StockTakingListeners({
    super.key,
    required this.child,
    required this.onStockSaved,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<InvoiceCubit, InvoiceState>(
          listenWhen: (prev, curr) =>
              curr is InvoiceError ||
              curr is InvoiceExported ||
              (prev is InvoiceSearching && curr is InvoiceLoaded),
          listener: _onInvoiceStateChanged,
        ),
        BlocListener<StockCubit, StockState>(
          listenWhen: (previous, current) =>
              previous.addStockState != current.addStockState,
          listener: _onStockStateChanged,
        ),
      ],
      child: child,
    );
  }

  void _onInvoiceStateChanged(BuildContext context, InvoiceState state) {
    if (state is InvoiceError) {
      context.showStockError(state.message);
    } else if (state is InvoiceExported) {
      context.showStockSuccess('export_success'.tr());
    } else if (state is InvoiceLoaded && state.products.isNotEmpty) {
      final added = state.products.last;
      context.showStockSuccess(
        '${'product_added'.tr()}: ${added.displayName(context.isArabic)}',
      );
    }
  }

  void _onStockStateChanged(BuildContext context, StockState state) {
    final addStockState = state.addStockState;

    if (addStockState.status == Status.success) {
      context.showStockSuccess(
        addStockState.data?.message ?? 'stock_taking.save_success'.tr(),
      );
      context.read<InvoiceCubit>().clearInvoice();
      context.read<StockCubit>().resetAddStockState();
      onStockSaved();
    }

    if (addStockState.status == Status.failure) {
      context.showStockError(
        addStockState.errorMessage ?? 'stock_taking.save_error'.tr(),
      );
      context.read<StockCubit>().resetAddStockState();
    }
  }
}
