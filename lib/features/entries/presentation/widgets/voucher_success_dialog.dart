import 'package:easy_localization/easy_localization.dart';

import '../../entries_imports.dart';
import '../../../document_printing/document_printing_imports.dart'
    show DocumentPrintActions;
import '../../../main_reports/shared/printing/report_print_helpers.dart';
import '../printing/voucher_document.dart';
import '../printing/voucher_print_job.dart';

class VoucherSuccessDialog extends StatelessWidget {
  const VoucherSuccessDialog({
    super.key,
    required this.response,
    required this.onDone,
    this.document,
  });

  final PostEntryResponseModel response;
  final VoidCallback onDone;
  final VoucherDocumentData? document;

  static Future<void> show(
    BuildContext context, {
    required PostEntryResponseModel response,
    required VoidCallback onDone,
    VoucherDocumentData? document,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => VoucherSuccessDialog(
        response: response,
        onDone: onDone,
        document: document,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      titlePadding: EdgeInsets.only(top: 24.h, left: 24.w, right: 24.w),
      contentPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
      actionsPadding: EdgeInsets.only(bottom: 16.h, left: 24.w, right: 24.w),
      title: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_circle, color: Colors.green, size: 48.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            'voucher_saved_success'.tr(),
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
      content: Padding(
        padding: EdgeInsets.symmetric(vertical: 4.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (response.entryNumber != null)
              _EntryNumberBadge(entryNumber: response.entryNumber.toString()),
            if (document != null) ...[
              SizedBox(height: 12.h),
              Center(
                child: DocumentPrintActions(
                  autoPrint: true,
                  background: AppColors.blue,
                  jobFactory: (c) => VoucherPrintJob.build(
                    ReportPrintHelpers.context(c),
                    document!,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              onDone();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.blue,
              foregroundColor: AppColors.white,
              padding: EdgeInsets.symmetric(vertical: 14.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
              elevation: 0,
            ),
            child: Text(
              'keyboard.done'.tr(),
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}

class _EntryNumberBadge extends StatelessWidget {
  const _EntryNumberBadge({required this.entryNumber});

  final String entryNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.blue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.blue.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${'voucher_number'.tr()}: ',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
          Text(
            entryNumber,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.blue,
            ),
          ),
        ],
      ),
    );
  }
}

class VoucherSaveButton extends StatelessWidget {
  const VoucherSaveButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
  });

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: isLoading ? null : onPressed,
      backgroundColor: isLoading ? AppColors.textMuted : AppColors.brand,
      foregroundColor: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      icon: isLoading
          ? SizedBox(
              height: 20.h,
              width: 20.w,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Icon(Icons.save, size: 20.sp),
      label: Text(
        isLoading ? 'loading'.tr() : 'save_voucher'.tr(),
        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
      ),
    );
  }
}
