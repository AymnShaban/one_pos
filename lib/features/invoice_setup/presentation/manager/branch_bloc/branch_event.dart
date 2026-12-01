part of '../../../invoice_setup_imports.dart';

abstract class BranchEvent extends Equatable {
  const BranchEvent();

  @override
  List<Object?> get props => [];
}

class LoadBranches extends BranchEvent {
  const LoadBranches();
}

class SelectBranchById extends BranchEvent {
  final int branchId;
  const SelectBranchById(this.branchId);

  @override
  List<Object?> get props => [branchId];
}
