import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../activation_method_card.dart';

class ActivationMethodsRow extends StatelessWidget {
  const ActivationMethodsRow({super.key, required this.onScanBarcode});

  final VoidCallback onScanBarcode;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ActivationMethodCard(
          icon: Icons.qr_code_scanner_rounded,
          titleKey: 'auth.scan_barcode',
          subtitleKey: 'auth.scan_barcode_subtitle',
          accent: AppColors.mainAppColor,
          onTap: onScanBarcode,
        ),
      ],
    );
  }
}
