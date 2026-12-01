import 'package:easy_localization/easy_localization.dart';

import '../../utils/helper.dart';

class ReportViewFab extends StatelessWidget {
  const ReportViewFab({
    super.key,
    required this.isLoading,
    required this.onPressed,
    this.label,
  });

  final bool isLoading;
  final VoidCallback onPressed;

  final String? label;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: isLoading ? null : onPressed,
      backgroundColor: isLoading ? AppColors.textMuted : AppColors.blue,
      foregroundColor: AppColors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      icon: isLoading
          ? SizedBox(
              height: 20.h,
              width: 20.w,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.white,
              ),
            )
          : Icon(Icons.visibility, size: 20.sp),
      label: Text(
        isLoading ? 'loading'.tr() : (label ?? 'view_report'.tr()),
        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
      ),
    );
  }
}
