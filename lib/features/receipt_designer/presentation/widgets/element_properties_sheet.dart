import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/receipt_template.dart';
import '../manager/receipt_designer_bloc.dart';
import 'designer_sheet_grip.dart';
import 'element_logo_card.dart';
import 'element_props_controls.dart';
import 'element_text_field.dart';
import 'element_props_parts.dart';

class ElementPropertiesSheet extends StatelessWidget {
  const ElementPropertiesSheet({super.key, required this.elementId});

  final String elementId;

  static Future<void> show(BuildContext context, String elementId) {
    final bloc = context.read<ReceiptDesignerBloc>();
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.whiteColor,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: ElementPropertiesSheet(elementId: elementId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';
    return BlocBuilder<ReceiptDesignerBloc, ReceiptDesignerState>(
      buildWhen: (p, c) => p.draft != c.draft || p.company != c.company,
      builder: (context, state) {
        final bloc = context.read<ReceiptDesignerBloc>();
        final el = state.draft.elements
            .where((e) => e.id == elementId)
            .cast<ReceiptElement?>()
            .firstWhere((_) => true, orElse: () => null);
        if (el == null) return const SizedBox.shrink();
        final t = el.type;
        final showAlign =
            t != ReceiptElementType.divider && t != ReceiptElementType.spacer;
        final showFont = showAlign && !t.isLogo;
        void update(ReceiptDesignerSelectedElementUpdated e) => bloc.add(e);

        return Padding(
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            top: 4.h,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DesignerSheetGrip(),
                ElementSheetTitle(type: t),
                SizedBox(height: 8.h),
                PropsCard(
                  child: Column(
                    children: [
                      PropsSwitchRow(
                        label: 'receipt_designer.visible'.tr(),
                        value: el.visible,
                        onToggle: () =>
                            bloc.add(ReceiptDesignerVisibilityToggled(el.id)),
                      ),
                      if (showFont) ...[
                        Divider(height: 14.h, color: AppColors.line),
                        PropsSwitchRow(
                          label: 'receipt_designer.bold'.tr(),
                          value: el.bold,
                          onToggle: () => update(
                            ReceiptDesignerSelectedElementUpdated(
                              bold: !el.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (showAlign)
                  PropsLabeledCard(
                    label: 'receipt_designer.alignment'.tr(),
                    gap: 10.h,
                    child: ElementAlignSelector(
                      align: el.align,
                      isAr: isAr,
                      onChanged: (a) => update(
                        ReceiptDesignerSelectedElementUpdated(align: a),
                      ),
                    ),
                  ),
                if (showFont)
                  PropsLabeledCard(
                    label: 'receipt_designer.font_size'.tr(),
                    child: FontSizeSlider(
                      fontSize: el.fontSize,
                      onChanged: (v) => update(
                        ReceiptDesignerSelectedElementUpdated(fontSize: v),
                      ),
                    ),
                  ),
                if (t.isLogo)
                  ElementLogoCard(
                    logoPath: state.company.logoPath,
                    useDefaultLogo: state.draft.useDefaultLogo,
                    logoHeight: el.logoHeight,
                    onLogoPicked: (path) => bloc.add(
                      ReceiptDesignerCompanyUpdated(
                        state.company.copyWith(logoPath: path),
                      ),
                    ),
                    onUseDefault: () =>
                        bloc.add(ReceiptDesignerCustomLogoRemoved()),
                    onHeightChanged: (v) => update(
                      ReceiptDesignerSelectedElementUpdated(logoHeight: v),
                    ),
                  ),
                if (t == ReceiptElementType.spacer)
                  PropsLabeledCard(
                    label: 'receipt_designer.spacing'.tr(),
                    child: Slider(
                      min: 0,
                      max: 10,
                      divisions: 10,
                      activeColor: AppColors.mainAppColor,
                      value: el.spacing.clamp(0, 10).toDouble(),
                      onChanged: (v) => update(
                        ReceiptDesignerSelectedElementUpdated(
                          spacing: v.round(),
                        ),
                      ),
                    ),
                  ),
                if (ElementTextField.isEditable(t))
                  PropsLabeledCard(
                    label: 'receipt_designer.custom_text'.tr(),
                    gap: 8.h,
                    child: ElementTextField(
                      element: el,
                      company: state.company,
                      onCustomText: (v) => update(
                        ReceiptDesignerSelectedElementUpdated(customText: v),
                      ),
                      onCompany: (c) =>
                          bloc.add(ReceiptDesignerCompanyUpdated(c)),
                    ),
                  ),
                SizedBox(height: 4.h),
                RemoveElementButton(
                  onPressed: () {
                    bloc.add(ReceiptDesignerElementRemoved(el.id));
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
