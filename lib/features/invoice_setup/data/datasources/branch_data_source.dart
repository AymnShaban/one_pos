part of '../../invoice_setup_imports.dart';

abstract interface class BranchDataSource {
  Future<Either<Failure, List<BranchModel>>> getBranches();
}

class BranchDataSourceImpl implements BranchDataSource {
  final GenericDataSource _generic;

  BranchDataSourceImpl(this._generic);

  @override
  Future<Either<Failure, List<BranchModel>>> getBranches() {
    return _generic.fetchData<BranchModel>(
      endpoint: EndPoints.getCompanyBranchesByUser,
      fromJson: BranchModel.fromJson,
    );
  }
}
