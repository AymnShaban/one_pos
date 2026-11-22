part of '../../../new_invoice_imports.dart';

class _NewInvoiceTopBar extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const _NewInvoiceTopBar({required this.title, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.mainAppColor,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      child: Row(
        children: [
          _TopBarIconButton(
            icon: Icons.arrow_back_ios_rounded,
            size: 20.sp,
            onTap: onBack,
          ),
          SizedBox(width: 8.w),
          _TopBarIconButton(
            icon: Icons.search_rounded,
            size: 24.sp,
            onTap: () {},
          ),
          const Spacer(),
          Text(
            title,
            style: AppTextTheme.body2Bold.copyWith(color: AppColors.white),
          ),
          const Spacer(),
          const _CartCountBadge(),
        ],
      ),
    );
  }
}

class _TopBarIconButton extends StatelessWidget {
  final IconData icon;
  final double size;
  final VoidCallback onTap;

  const _TopBarIconButton({
    required this.icon,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Icon(icon, color: AppColors.white, size: size),
      ),
    );
  }
}

class _CartCountBadge extends StatelessWidget {
  const _CartCountBadge();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CartBloc, CartState, int>(
      selector: (state) => state.activeItems.length,
      builder: (context, count) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              Icons.shopping_cart_rounded,
              color: AppColors.white,
              size: 26.sp,
            ),
            if (count > 0)
              Positioned(
                top: -6.h,
                right: -6.w,
                child: Container(
                  width: 18.w,
                  height: 18.w,
                  decoration: BoxDecoration(
                    color: AppColors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$count',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 9.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _NewInvoiceBottomBar extends StatelessWidget {
  static final DateFormat _dateFormat = DateFormat('yyyy/MM/dd', 'en_US');

  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _NewInvoiceBottomBar({required this.onPrevious, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.whiteColor,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      child: Row(
        children: [
          // Flexible sections so long (localized) labels can never overflow the
          // row on small phones; the date keeps the larger share.
          Expanded(
            flex: 3,
            child: Container(
              height: 40.h,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.backgroundColor,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: AppColors.mainAppColor.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    color: AppColors.mainAppColor,
                    size: 14.sp,
                  ),
                  SizedBox(width: 6.w),
                  Flexible(
                    child: Text(
                      _dateFormat.format(DateTime.now()),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          AppTextTheme.caption.copyWith(color: AppColors.black),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            flex: 2,
            child: _BottomButton(
              label: 'new_invoice.previous'.tr(),
              color: AppColors.secondaryColor,
              onTap: onPrevious,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            flex: 2,
            child: _BottomButton(
              label: 'new_invoice.next'.tr(),
              color: AppColors.mainAppColor,
              onTap: onNext,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _BottomButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
        elevation: 0,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: AppTextTheme.caption.copyWith(
          color: AppColors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}