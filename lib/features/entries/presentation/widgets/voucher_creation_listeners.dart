import 'package:easy_localization/easy_localization.dart';

import '../../../main_reports/branch_profit_report/branch_profit_import.dart';
import '../../entries_imports.dart';
import '../printing/voucher_document.dart';
import '../printing/voucher_print_job.dart';

class VoucherCreationListeners extends StatelessWidget {
  const VoucherCreationListeners({
    super.key,
    required this.child,
    required this.onVoucherCreated,
    required this.onPatternsLoaded,
    required this.onPatternsFailed,
    required this.onMainAccountsLoaded,
    required this.onFirstBranchLoaded,
  });

  final Widget child;
  final void Function(PostEntryResponseModel, VoucherDocumentData?)
  onVoucherCreated;
  final ValueChanged<List<VoucherTypeModel>> onPatternsLoaded;
  final VoidCallback onPatternsFailed;
  final ValueChanged<List<AccountModel>> onMainAccountsLoaded;
  final ValueChanged<BranchModel> onFirstBranchLoaded;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<VoucherCreationBloc, BaseState<PostEntryResponseModel>>(
          listenWhen: (prev, curr) => prev.status != curr.status,
          listener: (context, state) {
            if (state.status == Status.failure) {
              context.showErrorMessage(
                state.errorMessage ?? 'error_creating_voucher'.tr(),
              );
            }
            if (state.status == Status.success && state.data != null) {
              onVoucherCreated(
                state.data!,
                VoucherPrintJob.fromSaved(
                  context,
                  request:
                      state.metadata[VoucherPrintJob.requestKey]
                          as PostEntryRequestModel?,
                  response: state.data!,
                ),
              );
            }
          },
        ),
        BlocListener<EntriesBloc, BaseState<List<VoucherTypeModel>>>(
          listenWhen: (prev, curr) => prev.status != curr.status,
          listener: (context, state) {
            if (state.status == Status.failure) {
              context.showErrorMessage(
                state.errorMessage ?? 'error_loading_patterns'.tr(),
              );
              onPatternsFailed();
            }
            if (state.status == Status.success && state.data != null) {
              onPatternsLoaded(state.data ?? []);
            }
          },
        ),
        BlocListener<FillAccountsBloc, BaseState<List<AccountModel>>>(
          listenWhen: (prev, curr) => prev.status != curr.status,
          listener: (context, state) {
            if (state.status == Status.failure) {
              context.showErrorMessage(
                state.errorMessage ?? 'error_loading_main_accounts'.tr(),
              );
            }
            if (state.status == Status.success && state.data != null) {
              onMainAccountsLoaded(state.data!);
            }
          },
        ),
        BlocListener<MainAccountsBloc, BaseState<List<AccountModel>>>(
          listenWhen: (prev, curr) => prev.status != curr.status,
          listener: (context, state) {
            if (state.status == Status.failure) {
              context.showErrorMessage(
                state.errorMessage ?? 'error_loading_person_accounts'.tr(),
              );
            }
          },
        ),
        BlocListener<CurrenciesBloc, CurrenciesState>(
          listenWhen: (prev, curr) => prev.status != curr.status,
          listener: _onCurrenciesChanged,
        ),
        BlocListener<BranchesBloc, BranchesState>(
          listenWhen: (prev, curr) => prev.status != curr.status,
          listener: (context, state) {
            if (state.status == Status.failure) {
              context.showErrorMessage(
                state.errorMessage ?? 'error_loading_branches'.tr(),
              );
            }
            if (state.status == Status.success && state.branches.isNotEmpty) {
              onFirstBranchLoaded(state.branches.first);
            }
          },
        ),
      ],
      child: child,
    );
  }

  void _onCurrenciesChanged(BuildContext context, CurrenciesState state) {
    if (state.status == Status.failure) {
      context.showErrorMessage(
        state.errorMessage ?? 'error_loading_currencies'.tr(),
      );
    }
    if (state.status == Status.success &&
        state.currencies.isNotEmpty &&
        state.selectedCurrency == null) {
      final firstCurrency = state.currencies.first;
      context.read<CurrenciesBloc>().add(
        SelectCurrency(
          currencyId: firstCurrency.currencyID,
          exchangeRate: firstCurrency.rate,
        ),
      );
    }
  }
}
