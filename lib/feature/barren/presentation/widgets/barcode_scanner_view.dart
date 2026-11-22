import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:one_pos/core/widgets/feedback/feedback.dart';

/// Full-screen barcode scanner view
class BarcodeScannerView extends StatefulWidget {
  final Function(String barcode) onBarcodeScanned;

  const BarcodeScannerView({super.key, required this.onBarcodeScanned});

  /// Requests camera permission and, when granted, pushes the scanner view.
  /// Shows a localized denial message otherwise. Shared by every call site
  /// that opens the scanner (home stock-taking, sales tab, etc.).
  static Future<void> openWithPermission(
    BuildContext context, {
    required Function(String barcode) onBarcodeScanned,
  }) async {
    final status = await Permission.camera.request();
    if (!context.mounted) return;
    if (status.isGranted) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              BarcodeScannerView(onBarcodeScanned: onBarcodeScanned),
        ),
      );
    } else {
      AppSnackBar.show(
        context,
        'camera_permission_denied'.tr(),
        type: AppSnackBarType.warning,
      );
    }
  }

  @override
  State<BarcodeScannerView> createState() => _BarcodeScannerViewState();
}

class _BarcodeScannerViewState extends State<BarcodeScannerView> {
  MobileScannerController? controller;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
    );
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  void _handleBarcode(BarcodeCapture capture) {
    if (_isProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final String? code = barcodes.first.rawValue;
    if (code != null && code.isNotEmpty) {
      _isProcessing = true;
      // PRN-018: leave the scanner route first, so a callback that opens a
      // dialog/route is not popped instead of the scanner.
      final onScanned = widget.onBarcodeScanned;
      Navigator.of(context).pop();
      onScanned(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'scanning'.tr(),
          style: TextStyle(color: Colors.white, fontSize: 18.sp),
        ),
      ),
      body: Stack(
        children: [
          // Camera preview
          MobileScanner(controller: controller, onDetect: _handleBarcode),

          // Scanning frame overlay
          Center(
            child: Container(
              width: 300.w,
              height: 200.h,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),

          // Instructions
          Positioned(
            bottom: 50.h,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  'scan_or_type_barcode'.tr(),
                  style: TextStyle(color: Colors.white, fontSize: 16.sp),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
