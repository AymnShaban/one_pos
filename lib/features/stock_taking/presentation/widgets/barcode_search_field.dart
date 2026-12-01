import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/utils/helper.dart';

class BarcodeSearchField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onScanPressed;
  final Function(String barcode)? onBarcodeEntered;
  final FocusNode? focusNode;

  const BarcodeSearchField({
    super.key,
    required this.controller,
    required this.onScanPressed,
    this.onBarcodeEntered,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.qr_code_scanner,
                size: 18.sp,
                color: Colors.black87,
              ),
              onPressed: onScanPressed,
            ),
          ),
          SizedBox(width: 6.w),
          SizedBox(
            width: 100,
            height: 35,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              textAlign: TextAlign.right,
              keyboardType: TextInputType.number,
              onSubmitted: (value) {
                final barcode = value.trim();
                if (barcode.isNotEmpty && onBarcodeEntered != null) {
                  onBarcodeEntered!(barcode);
                }
              },
              style: AppTextTheme.captionBold,
              decoration: InputDecoration(
                hintText: 'scan_barcode'.tr(),
                hintStyle: AppTextTheme.caption.copyWith(color: Colors.black45),
                contentPadding: EdgeInsets.symmetric(horizontal: 10.w),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: Colors.black, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: Colors.black, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: Colors.black, width: 2.0),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
