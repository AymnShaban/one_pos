import 'package:easy_localization/easy_localization.dart';
import 'package:one_pos/core/helper/helper.dart';

import '../../../main/main_reports/shared/store/data/models/store_model.dart';
import '../cubit/stock_cubit/stock_cubit.dart';
import '../cubit/stock_cubit/stock_state.dart';
import 'store_display_name.dart';

class StoreSelectorField extends StatelessWidget {
  final StoreModel? selectedStore;
  final ValueChanged<List<StoreModel>> onOpenPicker;

  const StoreSelectorField({
    super.key,
    required this.selectedStore,
    required this.onOpenPicker,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StockCubit, StockState>(
      buildWhen: (previous, current) =>
          previous.storesState != current.storesState,
      builder: (context, state) {
        final stores = state.storesState.data ?? const <StoreModel>[];
        final isLoading = state.storesState.status == Status.loading;
        final hasError = state.storesState.status == Status.failure;

        return InkWell(
          onTap: () {
            if (isLoading) return;
            if (stores.isEmpty) {
              context.read<StockCubit>().getStores();
              return;
            }
            onOpenPicker(stores);
          },
          borderRadius: BorderRadius.circular(10.r),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: double.infinity,
            height: 62.h,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: selectedStore != null
                    ? AppColors.brand.withValues(alpha: 0.65)
                    : AppColors.borderColor,
                width: selectedStore != null ? 1.1 : 1,
              ),
            ),
            child: Row(
              children: [
                _StoreSelectorIcon(isLoading: isLoading),
                SizedBox(width: 10.w),
                Expanded(
                  child: _StoreSelectorLabel(
                    selectedStore: selectedStore,
                    isLoading: isLoading,
                    hasError: hasError,
                  ),
                ),
                SizedBox(width: 8.w),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textMuted,
                  size: 22.sp,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StoreSelectorIcon extends StatelessWidget {
  final bool isLoading;

  const _StoreSelectorIcon({required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38.w,
      height: 38.w,
      decoration: BoxDecoration(
        color: AppColors.brandLight,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: isLoading
          ? Padding(
              padding: EdgeInsets.all(10.w),
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.brand,
              ),
            )
          : Icon(
              Icons.store_outlined,
              color: AppColors.brand,
              size: 21.sp,
            ),
    );
  }
}

class _StoreSelectorLabel extends StatelessWidget {
  final StoreModel? selectedStore;
  final bool isLoading;
  final bool hasError;

  const _StoreSelectorLabel({
    required this.selectedStore,
    required this.isLoading,
    required this.hasError,
  });

  String get _title {
    if (isLoading) return 'stock_taking.loading_stores'.tr();
    if (hasError) return 'stock_taking.failed_to_load_stores'.tr();
    return selectedStore?.displayName ?? 'stock_taking.select_store'.tr();
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = selectedStore?.displaySubtitle ?? '';

    return Row(
      children: [
        Flexible(
          child: Text(
            _title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (subtitle.isNotEmpty) ...[
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              '• $subtitle',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.sp,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ],
        if (hasError) ...[
          SizedBox(width: 8.w),
          Text(
            'stock_taking.retry'.tr(),
            style: TextStyle(
              fontSize: 10.sp,
              color: AppColors.red,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}
