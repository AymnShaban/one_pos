import '../../../../core/widgets/state_views/state_views.dart';
import '../../entries_imports.dart';
import 'voucher_success_dialog.dart';

class VoucherAccentIcon extends StatelessWidget {
  const VoucherAccentIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34.w,
      height: 34.h,
      decoration: BoxDecoration(
        color: AppColors.blue,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Icon(Icons.receipt_long, color: AppColors.white, size: 16.sp),
    );
  }
}

class VoucherLoadingLayer extends StatelessWidget {
  const VoucherLoadingLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      VoucherCreationBloc,
      BaseState<PostEntryResponseModel>,
      bool
    >(
      selector: (state) => state.status == Status.loading,
      builder: (_, isLoading) =>
          isLoading ? const AppLoadingOverlay() : const SizedBox.shrink(),
    );
  }
}

class VoucherSaveFab extends StatelessWidget {
  final VoidCallback onPressed;

  const VoucherSaveFab({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      VoucherCreationBloc,
      BaseState<PostEntryResponseModel>,
      bool
    >(
      selector: (state) => state.status == Status.loading,
      builder: (_, isLoading) =>
          VoucherSaveButton(isLoading: isLoading, onPressed: onPressed),
    );
  }
}
