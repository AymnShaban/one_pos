part of '../../../invoice_collection_imports.dart';

String formatCollectionDate(DateTime date) =>
    '${date.year}/'
    '${date.month.toString().padLeft(2, '0')}/'
    '${date.day.toString().padLeft(2, '0')}';

class CollectionDateButton extends StatelessWidget {
  final String value;
  final ValueChanged<String> onPicked;

  const CollectionDateButton({
    super.key,
    required this.value,
    required this.onPicked,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final picked = await AppDatePicker.show(
          context: context,
          initialDate: DateTime.now(),
        );

        if (picked != null) {
          onPicked(formatCollectionDate(picked));
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              color: AppColors.mainAppColor,
              size: 14.sp,
            ),
            SizedBox(width: 6.w),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  value,
                  maxLines: 1,
                  style: AppTextTheme.caption.copyWith(color: AppColors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
