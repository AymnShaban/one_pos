part of '../../sales_imports.dart';

class SalesDropdown<T> extends StatelessWidget {
  final T? value;
  final String hint;
  final List<T> items;
  final String Function(T item) labelOf;
  final ValueChanged<T?> onChanged;

  const SalesDropdown({
    super.key,
    required this.value,
    required this.hint,
    required this.items,
    required this.labelOf,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final itemStyle = AppTextTheme.caption.copyWith(color: AppColors.black);
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.whiteColor,
        hintText: hint,
        hintStyle: AppTextTheme.caption.copyWith(color: AppColors.grey),
        contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 0),
        isDense: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: const BorderSide(
            color: AppColors.mainAppColor,
            width: 1.5,
          ),
        ),
      ),
      items: items
          .map(
            (item) => DropdownMenuItem<T>(
              value: item,
              child: Text(
                labelOf(item),
                overflow: TextOverflow.ellipsis,
                style: itemStyle,
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
      style: itemStyle,
    );
  }
}

class SalesSelector extends StatelessWidget {
  final String label;
  final Status status;
  final bool isEmpty;
  final VoidCallback onRetry;
  final Widget child;

  const SalesSelector({
    super.key,
    required this.label,
    required this.status,
    required this.isEmpty,
    required this.onRetry,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final Widget field;
    if (status == Status.loading) {
      field = _box(
        borderColor: Colors.grey.shade300,
        child: SizedBox(
          width: 14.w,
          height: 14.w,
          child: const CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.mainAppColor,
          ),
        ),
      );
    } else if (status == Status.failure) {
      field = SalesRetryBox(
        onTap: onRetry,
        borderColor: AppColors.red,
        icon: Icons.error_outline,
        color: AppColors.red,
        text: 'common.error'.tr(),
      );
    } else if (isEmpty) {
      field = SalesRetryBox(
        onTap: onRetry,
        borderColor: Colors.grey.shade400,
        icon: Icons.refresh,
        color: AppColors.grey,
        text: 'common.retry'.tr(),
      );
    } else {
      field = child;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(color: AppColors.black),
        ),
        SizedBox(height: 4.h),
        field,
      ],
    );
  }

  Widget _box({required Color borderColor, required Widget child}) {
    return Container(
      height: 40.h,
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: borderColor),
      ),
      child: Center(child: child),
    );
  }
}

class SalesRetryBox extends StatelessWidget {
  final VoidCallback onTap;
  final Color borderColor;
  final IconData icon;
  final Color color;
  final String text;

  const SalesRetryBox({
    super.key,
    required this.onTap,
    required this.borderColor,
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        height: 40.h,
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14.sp, color: color),
            SizedBox(width: 4.w),
            Flexible(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: AppTextTheme.caption.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
