import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/helper/helper.dart';

import '../../../../core/widgets/state_views/state_views.dart';
import '../../../main/main_reports/shared/store/data/models/store_model.dart';
import 'store_display_name.dart';

class StorePickerSheet extends StatelessWidget {
  final List<StoreModel> stores;
  final StoreModel? selectedStore;
  final ValueChanged<StoreModel> onStoreSelected;

  const StorePickerSheet({
    super.key,
    required this.stores,
    required this.selectedStore,
    required this.onStoreSelected,
  });

  static Future<void> show(
    BuildContext context, {
    required List<StoreModel> stores,
    required StoreModel? selectedStore,
    required ValueChanged<StoreModel> onStoreSelected,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.62,
        child: StorePickerSheet(
          stores: stores,
          selectedStore: selectedStore,
          onStoreSelected: (store) {
            Navigator.of(sheetContext).pop();
            onStoreSelected(store);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      child: Column(
        children: [
          SizedBox(height: 6.h),
          Container(
            width: 34.w,
            height: 3.h,
            decoration: BoxDecoration(
              color: AppColors.borderColor,
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
          const _StorePickerHeader(),
          SizedBox(height: 2.h),
          Expanded(
            child: stores.isEmpty
                ? AppEmptyView(
                    title: 'stock_taking.no_stores'.tr(),
                    icon: Icons.storefront_outlined,
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(12.w, 1.h, 12.w, 10.h),
                    itemCount: stores.length,
                    separatorBuilder: (_, __) => SizedBox(height: 4.h),
                    itemBuilder: (context, index) {
                      final store = stores[index];
                      return StorePickerTile(
                        store: store,
                        isSelected: selectedStore?.id == store.id,
                        onTap: () => onStoreSelected(store),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _StorePickerHeader extends StatelessWidget {
  const _StorePickerHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 8.w, 7.h),
      child: Row(
        children: [
          Container(
            width: 34.w,
            height: 34.w,
            decoration: BoxDecoration(
              color: AppColors.brandLight,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(
              Icons.store_outlined,
              color: AppColors.brand,
              size: 18.sp,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'stock_taking.select_store'.tr(),
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          SizedBox(
            width: 32.w,
            height: 32.w,
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(
                Icons.close_rounded,
                size: 18.sp,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StorePickerTile extends StatelessWidget {
  final StoreModel store;
  final bool isSelected;
  final VoidCallback onTap;

  const StorePickerTile({
    super.key,
    required this.store,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = store.displaySubtitle;

    return InkWell(
      borderRadius: BorderRadius.circular(8.r),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 50.h,
        padding: EdgeInsets.symmetric(horizontal: 9.w),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected ? AppColors.brand : AppColors.borderColor,
            width: isSelected ? 1.1 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 31.w,
              height: 31.w,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.brandLight : AppColors.lightGray,
                borderRadius: BorderRadius.circular(7.r),
              ),
              child: Icon(
                Icons.storefront_outlined,
                color: isSelected ? AppColors.brand : AppColors.textMuted,
                size: 17.sp,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9.sp,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(width: 5.w),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isSelected ? AppColors.brand : AppColors.borderColor,
              size: 18.sp,
            ),
          ],
        ),
      ),
    );
  }
}
