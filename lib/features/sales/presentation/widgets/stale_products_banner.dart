part of '../../sales_imports.dart';

class StaleProductsBanner extends StatelessWidget {
  const StaleProductsBanner({super.key, required this.since});

  final DateTime since;

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('HH:mm', 'en').format(since);
    return Container(
      key: const ValueKey('sales_stale_banner'),
      margin: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 4.h),
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 8.h, 4.w, 8.h),
      decoration: BoxDecoration(
        color: AppColors.amberBg,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, size: 20.sp, color: AppColors.amber),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'sales.stale_products'.tr(namedArgs: {'time': time}),
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.textDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            key: const ValueKey('sales_stale_retry'),
            onPressed: () =>
                context.read<SalesBloc>().add(const RetryProducts()),
            child: Text('common.retry'.tr()),
          ),
        ],
      ),
    );
  }
}
