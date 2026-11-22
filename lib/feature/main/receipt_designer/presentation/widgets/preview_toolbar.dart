import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constant/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../data/models/receipt_template.dart';

/// Localized name of a paper ("80 mm", "A4"), shared by the designer and the
/// print sheet so both always name the saved paper the same way.
String receiptPaperLabel(ReceiptPaperWidth w) => w.isRoll
    ? 'receipt_designer.paper_mm'.tr(
        namedArgs: {'n': '${w.paperWidthMm.round()}'},
      )
    : 'receipt_designer.paper_a4'.tr();

/// Preview toolbar: paper segmented control (58 / 72 / 80 mm / A4) at the
/// start, zoom controls at the end.
class PreviewToolbar extends StatelessWidget {
  const PreviewToolbar({
    super.key,
    required this.paper,
    required this.onPaper,
    required this.zoom,
    required this.onZoom,
    this.minZoom = 50,
    this.maxZoom = 150,
  });

  final ReceiptPaperWidth paper;
  final ValueChanged<ReceiptPaperWidth> onPaper;
  final int zoom;
  final ValueChanged<int> onZoom;
  final int minZoom;
  final int maxZoom;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 10.h, 8.w, 10.h),
      child: Row(
        children: [
          // Takes the remaining width; scales down instead of overflowing on
          // very narrow phones / long translations.
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FittedBox(fit: BoxFit.scaleDown, child: _segmented()),
            ),
          ),
          SizedBox(width: 8.w),
          _zoomButton(
            Icons.zoom_out,
            'zoom_out',
            zoom > minZoom ? () => onZoom(zoom - 10) : null,
          ),
          Text(
            '$zoom%',
            textDirection: TextDirection.ltr,
            style: AppTextTheme.captionBold.copyWith(color: AppColors.textDark),
          ),
          _zoomButton(
            Icons.zoom_in,
            'zoom_in',
            zoom < maxZoom ? () => onZoom(zoom + 10) : null,
          ),
        ],
      ),
    );
  }

  Widget _zoomButton(IconData icon, String key, VoidCallback? onTap) =>
      IconButton(
        key: ValueKey(key),
        onPressed: onTap,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 38, height: 38),
        icon: Icon(icon, size: 24.sp),
        color: AppColors.mainAppColor,
        disabledColor: AppColors.textMuted,
      );

  Widget _segmented() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.lightGray,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final w in ReceiptPaperWidth.values)
            GestureDetector(
              key: ValueKey('paper_${w.name}'),
              onTap: () => onPaper(w),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: w == paper
                      ? AppColors.mainAppColor
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9.r),
                ),
                child: Text(
                  receiptPaperLabel(w),
                  style:
                      (w == paper
                              ? AppTextTheme.captionBold
                              : AppTextTheme.caption)
                          .copyWith(
                            color: w == paper
                                ? AppColors.whiteColor
                                : AppColors.textDark,
                          ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
