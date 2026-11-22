part of '../../live_sales_report_imports.dart';

const Color _liveSalesPrimary = Color(0xff3B5BDB);
const Color _liveSalesMuted = Color(0xff8A8F99);
const Color _liveSalesText = Color(0xff1A1A1A);
const Color _liveSalesNavyText = Color(0xff1A2B5C);

class _SectionCard extends StatelessWidget {
  final String? title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: _liveSalesPrimary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(12.r),
                ),
              ),
              child: Text(
                title!,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                  color: _liveSalesText,
                ),
              ),
            ),
          Padding(padding: EdgeInsets.all(12.w), child: child),
        ],
      ),
    );
  }
}

class _DisableWrap extends StatelessWidget {
  final bool enabled;
  final String? hint;
  final Widget child;

  const _DisableWrap({
    required this.enabled,
    required this.hint,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (enabled) return child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hint != null && hint!.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Row(
              children: [
                Icon(Icons.lock_outline, size: 14.sp, color: _liveSalesMuted),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    hint!,
                    style: TextStyle(fontSize: 11.sp, color: _liveSalesMuted),
                  ),
                ),
              ],
            ),
          ),
        Opacity(
          opacity: 0.45,
          child: IgnorePointer(ignoring: true, child: child),
        ),
      ],
    );
  }
}

class _CheckRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool?> onChanged;

  const _CheckRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(6.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 4.h),
        child: Row(
          children: [
            SizedBox(
              width: 20.w,
              height: 20.w,
              child: Checkbox(
                value: value,
                onChanged: onChanged,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                activeColor: _liveSalesPrimary,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 13.sp, color: _liveSalesText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
