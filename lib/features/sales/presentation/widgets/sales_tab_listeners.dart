part of '../../sales_imports.dart';

class SalesTabListeners extends StatelessWidget {
  final Widget child;

  const SalesTabListeners({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SalesBranchBloc, BaseState<BranchModel>>(
          listenWhen: (p, c) =>
              p.status != Status.success && c.status == Status.success,
          listener: (context, _) {
            final id = context.read<SalesBranchBloc>().selectedId;
            if (id != 0) {
              context.read<InvoiceSetupBloc>().add(
                LoadPatternsByBranch(branchId: id),
              );
            }
          },
        ),
        BlocListener<SalesCategoryBloc, BaseState<SalesCategoryModel>>(
          listenWhen: (prev, curr) =>
              prev.metadata['selectedCategoryId'] !=
              curr.metadata['selectedCategoryId'],
          listener: (context, state) {
            final id = state.metadata['selectedCategoryId'] as int?;
            context.read<SalesBloc>().add(FilterByCategory(id));
          },
        ),
        BlocListener<InvoiceSetupBloc, InvoiceSetupState>(
          listenWhen: (p, c) => p.selectedPatternId != c.selectedPatternId,
          listener: (context, state) {
            final id = state.selectedPatternId == -1
                ? null
                : state.selectedPatternId;
            context.read<SalesBloc>().add(SetActivePattern(id));
          },
        ),
      ],
      child: child,
    );
  }
}
