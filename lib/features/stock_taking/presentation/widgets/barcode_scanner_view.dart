import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:one_pos/core/navigation/guarded_navigation.dart';
import 'package:one_pos/core/permissions/permission_settings_prompt.dart';
import 'package:one_pos/core/widgets/feedback/feedback.dart';

class BarcodeScannerView extends StatefulWidget {
  final Function(String barcode) onBarcodeScanned;

  const BarcodeScannerView({super.key, required this.onBarcodeScanned});

  static bool _requesting = false;

  static Future<void> openWithPermission(
    BuildContext context, {
    required Function(String barcode) onBarcodeScanned,
  }) async {
    if (_requesting || GuardedNavigation.isOpen(BarcodeScannerView)) return;
    _requesting = true;
    final PermissionStatus status;
    try {
      status = await Permission.camera.request();
    } finally {
      _requesting = false;
    }
    if (!context.mounted) return;
    if (status.isGranted) {
      await GuardedNavigation.push<void>(
        context,
        BarcodeScannerView,
        MaterialPageRoute(
          builder: (_) =>
              BarcodeScannerView(onBarcodeScanned: onBarcodeScanned),
        ),
      );
    } else if (status.isPermanentlyDenied || status.isRestricted) {
      await PermissionSettingsPrompt.show(
        context,
        messageKey: 'permission.camera_settings',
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
          MobileScanner(controller: controller, onDetect: _handleBarcode),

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
