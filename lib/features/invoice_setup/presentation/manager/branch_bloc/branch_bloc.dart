part of '../../../invoice_setup_imports.dart';

class SalesBranchBloc extends Bloc<BranchEvent, BaseState<BranchModel>> {
  final BranchDataSource _dataSource;

  SalesBranchBloc({required BranchDataSource dataSource})
    : _dataSource = dataSource,
      super(const BaseState<BranchModel>()) {
    on<LoadBranches>(_onLoad);
    on<SelectBranchById>(_onSelect);
  }

  int get selectedId => (state.metadata['selectedId'] as int?) ?? 0;

  BranchModel? get selectedBranch {
    final id = selectedId;
    return state.items.where((b) => b.branchId == id).isNotEmpty
        ? state.items.firstWhere((b) => b.branchId == id)
        : null;
  }

  Future<void> _onLoad(
    LoadBranches event,
    Emitter<BaseState<BranchModel>> emit,
  ) async {
    if (state.status == Status.loading) return;
    if (state.status == Status.success && state.items.isNotEmpty) return;

    emit(state.copyWith(status: Status.loading));

    final result = await _dataSource.getBranches();
    result.fold(
      (failure) => emit(
        state.copyWith(status: Status.failure, errorMessage: failure.message),
      ),
      (all) {
        final active = all.where((b) => !b.deactivated).toList();

        final perms = appPermissionsOrNull;
        final scoped = perms == null
            ? active
            : active.where((b) => perms.isBranchAllowed(b.branchId)).toList();
        final visible = scoped.isNotEmpty ? scoped : active;

        final autoSelectedId = visible.isNotEmpty ? visible.first.branchId : 0;
        emit(
          state.copyWith(
            status: Status.success,
            items: visible,
            metadata: {'selectedId': autoSelectedId},
          ),
        );
      },
    );
  }

  void _onSelect(SelectBranchById event, Emitter<BaseState<BranchModel>> emit) {
    final perms = appPermissionsOrNull;
    if (perms != null && !perms.isBranchAllowed(event.branchId)) {
      return;
    }
    emit(state.copyWith(metadata: {'selectedId': event.branchId}));
  }
}
