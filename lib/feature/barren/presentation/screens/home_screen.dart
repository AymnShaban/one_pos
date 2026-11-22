import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';

import 'package:one_pos/core/helper/helper.dart';

import '../../../../core/services/service_locator/services_imports.dart';
import '../../../main/main_reports/shared/store/data/models/store_model.dart';

import '../../data/models/add_stock_items_request.dart';
import '../cubit/invoice_cubit.dart';
import '../cubit/stock_cubit/stock_cubit.dart';

import '../widgets/barcode_scanner_view.dart';
import '../widgets/clear_stock_dialog.dart';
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
      create: (_) => getIt<StockCubit>()..getStores(),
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
  static const _scannerChannel = EventChannel('com.example.one_pos/scanner');

  final TextEditingController _barcodeController = TextEditingController();
  final TextEditingController _quantityController =
      TextEditingController(text: '1');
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
    _scanSubscription = _scannerChannel.receiveBroadcastStream().listen(
      (dynamic barcode) {
        if (barcode is! String) return;
        final trimmed = barcode.trim();
        if (trimmed.isEmpty || !mounted) return;
        _processScannedBarcode(trimmed);
      },
      onError: (dynamic error) {
        debugPrint('Scanner channel error: $error');
      },
      cancelOnError: false,
    );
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

  void _processScannedBarcode(String barcode) {
    final trimmed = barcode.trim();
    if (trimmed.isEmpty) return;
    if (!_ensureStoreSelected()) return;

    _barcodeController.value = TextEditingValue(
      text: trimmed,
      selection: TextSelection.collapsed(offset: trimmed.length),
    );

    final quantity = double.tryParse(_quantityController.text.trim()) ?? 1.0;
    context.read<InvoiceCubit>().addProduct(trimmed, realQuantity: quantity);

    _resetInputs();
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
    final cubit = context.read<InvoiceCubit>();
    ClearStockDialog.show(
      context,
      onConfirm: () {
        cubit.clearInvoice();
        AppSnackBar.show(context, 'invoice_cleared'.tr(),
            type: AppSnackBarType.success);
      },
    );
  }

  Future<void> _saveStock() async {
    final invoiceCubit = context.read<InvoiceCubit>();
    // POS-013: commit a quantity still being typed first.
    await commitPendingEdits();
    if (!mounted) return;

    if (!invoiceCubit.isExcelExported) {
      context.showStockWarning(
        'stock_taking.export_excel_first'.tr(),
        icon: Icons.file_download_outlined,
      );
      return;
    }
    if (!_ensureStoreSelected()) return;

    final products = invoiceCubit.products;
    if (products.isEmpty) {
      context.showStockWarning(
        'stock_taking.add_products_first'.tr(),
        icon: Icons.inventory_2_outlined,
      );
      return;
    }

    // POS-011: the addStockItems contract carries an integer qty. Never
    // truncate a fractional count silently (0.5 → 0); stop and tell the user.
    if (products.any((p) => p.realQuantity != p.realQuantity.roundToDouble())) {
      context.showStockWarning(
        'stock_taking.fractional_not_supported'.tr(),
        icon: Icons.warning_amber_rounded,
      );
      return;
    }

    final request = AddStockItemsRequest(
      storeCode: _selectedStore!.id.toString(),
      items: [
        for (final product in products)
          AddStockItem(
            mtid: product.productId.toString(),
            qty: product.realQuantity.toInt(),
            barcode: product.barcode,
          ),
      ],
    );

    await context.read<StockCubit>().addStockItems(request);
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
              const Expanded(child: StockProductsSection()),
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
