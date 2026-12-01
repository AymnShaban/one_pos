import 'package:one_pos/core/utils/helper.dart';

class QuantityInputSection extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final VoidCallback onAddPressed;
  final VoidCallback? onBarcodePressed;
  final Function(String)? onSubmitted;

  const QuantityInputSection({
    super.key,
    required this.controller,
    this.focusNode,
    required this.onAddPressed,
    this.onBarcodePressed,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          GestureDetector(
            onTap: onAddPressed,
            child: Container(
              width: 30.w,
              height: 30.h,
              decoration: BoxDecoration(
                color: const Color(0xFFD4A5A5),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(Icons.add, color: Colors.white, size: 18.sp),
            ),
          ),
          SizedBox(width: 6.w),
          SizedBox(
            width: 100.w,
            height: 35,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              textAlign: TextAlign.center,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onSubmitted: onSubmitted,
              style: AppTextTheme.captionBold,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 8.h,
                ),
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
