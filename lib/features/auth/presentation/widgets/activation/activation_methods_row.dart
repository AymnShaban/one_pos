import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../activation_method_card.dart';

class ActivationMethodsRow extends StatelessWidget {
  const ActivationMethodsRow({
    super.key,
    required this.onScanBarcode,
    required this.onNfc,
  });

  final VoidCallback onScanBarcode;
  final VoidCallback onNfc;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ActivationMethodCard(
            icon: Icons.qr_code_scanner_rounded,
            titleKey: 'auth.scan_barcode',
            subtitleKey: 'auth.scan_barcode_subtitle',
            accent: AppColors.mainAppColor,
            onTap: onScanBarcode,
          ),
          const SizedBox(width: 12),
          ActivationMethodCard(
            icon: Icons.contactless_rounded,
            titleKey: 'auth.nfc_activation',
            subtitleKey: 'auth.nfc_activation_subtitle',
            accent: AppColors.mainAppColor,
            onTap: onNfc,
          ),
        ],
      ),
    );
  }
}
