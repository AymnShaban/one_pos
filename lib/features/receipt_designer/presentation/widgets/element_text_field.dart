import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/company_receipt_config.dart';
import '../../data/models/receipt_template.dart';

class ElementTextField extends StatelessWidget {
  const ElementTextField({
    super.key,
    required this.element,
    required this.company,
    required this.onCustomText,
    required this.onCompany,
  });

  final ReceiptElement element;
  final CompanyReceiptConfig company;
  final ValueChanged<String> onCustomText;
  final ValueChanged<CompanyReceiptConfig> onCompany;

  static bool isEditable(ReceiptElementType t) =>
      t.hasCustomText ||
      (t.isCompanyConfig && t != ReceiptElementType.companyLogo);

  @override
  Widget build(BuildContext context) {
    final t = element.type;
    final isCompany = t.isCompanyConfig && !t.isLogo;
    final initial = isCompany ? (company.textFor(t) ?? '') : element.customText;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(color: color),
    );
    return TextFormField(
      key: ValueKey('text_${element.id}'),
      initialValue: initial,
      minLines: 1,
      maxLines: 3,
      style: const TextStyle(color: AppColors.textDark),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.whiteColor,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        border: border(AppColors.line),
        enabledBorder: border(AppColors.line),
        focusedBorder: border(AppColors.mainAppColor),
      ),
      onChanged: (v) {
        if (isCompany) {
          onCompany(_withCompanyField(company, t, v));
        } else {
          onCustomText(v);
        }
      },
    );
  }
}

CompanyReceiptConfig _withCompanyField(
  CompanyReceiptConfig c,
  ReceiptElementType t,
  String v,
) {
  switch (t) {
    case ReceiptElementType.companyName:
      return c.copyWith(name: v);
    case ReceiptElementType.companyTagline:
      return c.copyWith(tagline: v);
    case ReceiptElementType.companyAddress:
      return c.copyWith(address: v);
    case ReceiptElementType.companyPhone:
      return c.copyWith(phone: v);
    case ReceiptElementType.companyEmail:
      return c.copyWith(email: v);
    case ReceiptElementType.taxNumber:
      return c.copyWith(taxNumber: v);
    case ReceiptElementType.commercialReg:
      return c.copyWith(commercialReg: v);
    default:
      return c;
  }
}
