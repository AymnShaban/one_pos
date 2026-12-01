import 'package:easy_localization/easy_localization.dart';
import '../../data/datasources/hardware_scanner_channel.dart';
import 'package:one_pos/core/utils/helper.dart';
import '../../../../core/di/services_imports.dart';
import '../../../../core/utils/quantity.dart';
import '../../../main_reports/shared/store/data/models/store_model.dart';

import '../../data/models/add_stock_items_request.dart';
import '../manager/invoice_bloc/invoice_bloc.dart';
import '../manager/stock_bloc/stock_bloc.dart';

import '../widgets/barcode_scanner_view.dart';
import '../widgets/clear_stock_dialog.dart';
import '../widgets/stock_products_tabs.dart';
import '../widgets/stock_taking_feedback.dart';
import '../widgets/stock_taking_input_row.dart';
import '../widgets/stock_taking_listeners.dart';
import '../widgets/stock_taking_sections.dart';
import '../widgets/store_picker_sheet.dart';
import '../widgets/store_selector_field.dart';
import 'package:one_pos/core/widgets/feedback/feedback.dart';

class BarrenStockTakingScreen extends StatelessWidget {
  const BarrenStockTakingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<StockBloc>()..add(const StockStoresRequested()),
      child: const _BarrenStockTakingView(),
    );
  }
}

class _BarrenStockTakingView extends StatefulWidget {
  const _BarrenStockTakingView();

  @override
  State<_BarrenStockTakingView> createState() => _BarrenStockTakingViewState();
}

class _BarrenStockTakingViewState extends State<_BarrenStockTakingView> {
  final TextEditingController _barcodeController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController(
    text: '1',
  );
  final FocusNode _barcodeFocusNode = FocusNode();
  final FocusNode _quantityFocusNode = FocusNode();

  StreamSubscription<dynamic>? _scanSubscription;
  StoreModel? _selectedStore;

  @override
  void initState() {
    super.initState();
    _startScannerListener();
    _focusBarcodeAfterFrame();
  }

  @override
  void dispose() {
    _scanSubscription?.cancel();
    _barcodeController.dispose();
    _quantityController.dispose();
    _barcodeFocusNode.dispose();
    _quantityFocusNode.dispose();
    super.dispose();
  }

  void _focusBarcodeAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _barcodeFocusNode.requestFocus();
    });
  }

  void _startScannerListener() {
    _scanSubscription = HardwareScannerChannel.listen((barcode) {
      if (!mounted) return;
      _processScannedBarcode(barcode);
    });
  }

  bool _ensureStoreSelected() {
    if (_selectedStore != null) return true;
    context.showStockWarning('stock_taking.select_store_first'.tr());
    return false;
  }

  void _resetInputs() {
    _barcodeController.clear();
    _quantityController.text = '1';
    _barcodeFocusNode.requestFocus();
  }

  bool _processScannedBarcode(String barcode) {
    final trimmed = barcode.trim();
    if (trimmed.isEmpty) return false;
    if (!_ensureStoreSelected()) return false;

    _barcodeController.value = TextEditingValue(
      text: trimmed,
      selection: TextSelection.collapsed(offset: trimmed.length),
    );

    final text = _quantityController.text.trim();
    final quantity = text.isEmpty ? 1 : Quantity.parse(text);
    if (quantity == null || quantity <= 0) {
      context.showStockWarning(
        'stock_taking.invalid_quantity'.tr(),
        icon: Icons.warning_amber_rounded,
      );
      return false;
    }
    context.read<InvoiceBloc>().add(
      InvoiceProductAdded(trimmed, realQuantity: quantity),
    );

    _resetInputs();
    return true;
  }

  void _openStorePicker(List<StoreModel> stores) {
    StorePickerSheet.show(
      context,
      stores: stores,
      selectedStore: _selectedStore,
      onStoreSelected: (store) {
        setState(() => _selectedStore = store);
        _focusBarcodeAfterFrame();
      },
    );
  }

  Future<void> _openScanner() async {
    if (!_ensureStoreSelected()) return;
    await BarcodeScannerView.openWithPermission(
      context,
      onBarcodeScanned: _processScannedBarcode,
    );
  }

  void _addProductManually() {
    if (!_ensureStoreSelected()) return;
    final barcode = _barcodeController.text.trim();
    if (barcode.isEmpty) return;
    _processScannedBarcode(barcode);
  }

  void _confirmClear() {
    final bloc = context.read<InvoiceBloc>();
    ClearStockDialog.show(
      context,
      onConfirm: () {
        bloc.add(const InvoiceCleared());
        AppSnackBar.show(
          context,
          'invoice_cleared'.tr(),
          type: AppSnackBarType.success,
        );
      },
    );
  }

  Future<void> _saveStock() async {
    final invoiceBloc = context.read<InvoiceBloc>();
    final stockBloc = context.read<StockBloc>();
    await commitPendingEdits();
    if (!mounted) return;

    if (!invoiceBloc.isExcelExported) {
      context.showStockWarning(
        'stock_taking.export_excel_first'.tr(),
        icon: Icons.file_download_outlined,
      );
      return;
    }
    if (!_ensureStoreSelected()) return;

    final products = invoiceBloc.products;
    if (products.isEmpty) {
      context.showStockWarning(
        'stock_taking.add_products_first'.tr(),
        icon: Icons.inventory_2_outlined,
      );
      return;
    }

    final request = AddStockItemsRequest.fromProducts(
      storeCode: _selectedStore!.id.toString(),
      products: products,
    );
    if (request == null) {
      context.showStockWarning(
        'stock_taking.fractional_not_supported'.tr(),
        icon: Icons.warning_amber_rounded,
      );
      return;
    }

    stockBloc.add(StockItemsSubmitted(request));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: const StockTakingAppBar(),
      body: StockTakingListeners(
        onStockSaved: _resetInputs,
        child: Padding(
          padding: EdgeInsets.all(6.w),
          child: Column(
            children: [
              StoreSelectorField(
                selectedStore: _selectedStore,
                onOpenPicker: _openStorePicker,
              ),
              SizedBox(height: 12.h),
              StockTakingInputRow(
                quantityController: _quantityController,
                barcodeController: _barcodeController,
                quantityFocusNode: _quantityFocusNode,
                barcodeFocusNode: _barcodeFocusNode,
                onAddPressed: _addProductManually,
                onScanPressed: _openScanner,
                onBarcodeEntered: _processScannedBarcode,
              ),
              SizedBox(height: 4.h),
              const StockSearchProgressBar(),
              SizedBox(height: 12.h),
              Expanded(
                child: StockProductsTabs(
                  onItemSelected: _processScannedBarcode,
                ),
              ),
              SizedBox(height: 10.h),
              const StockSummarySection(),
              SizedBox(height: 10.h),
              StockActionsSection(
                onSavePressed: _saveStock,
                onClearPressed: _confirmClear,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
