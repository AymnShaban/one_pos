import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/utils/helper.dart' show Either, Failure, Right;
import 'package:one_pos/features/invoice_collection/invoice_collection_imports.dart';
import 'package:one_pos/features/invoice_setup/invoice_setup_imports.dart'
    show BranchDataSource, BranchModel, SalesBranchBloc;

class _Collections implements InvoiceCollectionDataSource {
  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getCurrencies() async =>
      const Right([
        {'CurrencyID': 1, 'Rate': 1.0},
      ]);

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getPayWays() async =>
      Right([
        InvoiceCollectionDataSourceImpl.normalizePayWay({
          'code_PW': 1,
          'name_PW': 'نقدا',
          'eName_PW': 'Cash',
        }),
      ]);

  @override
  Future<Either<Failure, List<BondTypeModel>>> getBondTypes() async =>
      const Right([]);

  @override
  Future<Either<Failure, List<BondTypeModel>>> getBondTypesByBranch(
    int b,
  ) async => const Right([]);

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Branches implements BranchDataSource {
  @override
  Future<Either<Failure, List<BranchModel>>> getBranches() async => const Right(
    [BranchModel(branchId: 1, branchArName: 'رئيسي', branchEnName: 'Main')],
  );
}

void main() {
  setUp(() {
    GetIt.I
      ..registerFactory<InvoiceCollectionBloc>(
        () => InvoiceCollectionBloc(dataSource: _Collections()),
      )
      ..registerFactory<SalesBranchBloc>(
        () => SalesBranchBloc(dataSource: _Branches()),
      );
  });

  tearDown(() async => GetIt.I.reset());

  for (final size in const [Size(1080, 2400), Size(2560, 1600)]) {
    testWidgets('the existing collection screen lays out at $size with the '
        'server pay-way format', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = size.width > 2000 ? 2 : 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => const MaterialApp(home: InvoiceCollectionScreen()),
        ),
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(find.byType(InvoiceCollectionScreen), findsOne);
      expect(t.takeException(), isNull);
    });
  }
}
