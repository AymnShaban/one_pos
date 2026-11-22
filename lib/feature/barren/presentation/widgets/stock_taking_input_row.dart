import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/helper/helper.dart';

import 'barcode_search_field.dart';
import 'quantity_input_section.dart';

class StockTakingAppBar extends StatelessWidget implements PreferredSizeWidget {
  const StockTakingAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      title: Text(
        'scan_barcode'.tr(),
        style: TextStyle(
          fontSize: 20.sp,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }
}

class StockTakingInputRow extends StatelessWidget {
  final TextEditingController quantityController;
  final TextEditingController barcodeController;
  final FocusNode quantityFocusNode;
  final FocusNode barcodeFocusNode;
  final VoidCallback onAddPressed;
  final VoidCallback onScanPressed;
  final ValueChanged<String> onBarcodeEntered;

  const StockTakingInputRow({
    super.key,
    required this.quantityController,
    required this.barcodeController,
    required this.quantityFocusNode,
    required this.barcodeFocusNode,
    required this.onAddPressed,
    required this.onScanPressed,
    required this.onBarcodeEntered,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: QuantityInputSection(
            controller: quantityController,
            focusNode: quantityFocusNode,
            onAddPressed: onAddPressed,
            onBarcodePressed: barcodeFocusNode.requestFocus,
            onSubmitted: (_) => barcodeFocusNode.requestFocus(),
          ),
        ),
        Expanded(
          child: BarcodeSearchField(
            controller: barcodeController,
            focusNode: barcodeFocusNode,
            onScanPressed: () {
              barcodeFocusNode.requestFocus();
              onScanPressed();
            },
            onBarcodeEntered: onBarcodeEntered,
          ),
        ),
      ],
    );
  }
}
