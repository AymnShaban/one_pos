import 'package:flutter/material.dart';

import '../../data/models/receipt_branding.dart';

class ReceiptSignatureBlock extends StatelessWidget {
  const ReceiptSignatureBlock({
    super.key,
    required this.fontSize,
    required this.gap,
    this.color = Colors.black,
  });

  final double fontSize;

  final double gap;

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: gap * 2, bottom: gap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            ReceiptBranding.signatureLabel,
            textAlign: TextAlign.start,
            style: TextStyle(
              color: color,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              height: 1.25,
              decoration: TextDecoration.none,
            ),
          ),
          SizedBox(height: fontSize * 2.2),
          Container(height: 1.5, color: color),
        ],
      ),
    );
  }
}
