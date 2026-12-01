import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/main_reports/branch_profit_report/branch_profit_import.dart';
import 'package:one_pos/features/main_reports/item_profit_report/presentation/manager/item_profit_bloc.dart';
import 'package:one_pos/features/main_reports/item_profit_report/presentation/screens/item_profit_filters_screen.dart';
import 'package:one_pos/features/main_reports/shared/presentation/widgets/report_filter_widgets.dart';

import '../../../helpers/pump_app.dart';

BranchModel _branch(int id, String ar, String en) => BranchModel(
  id: id,
  braCode: '$id',
  braName: ar,
  braEName: en,
  braTel: '',
  braAddress: '',
  deactivated: false,
);

final _branches = [
  _branch(1, 'الفرع الرئيسي', 'Main branch'),
  _branch(2, 'فرع المدينة الشمالية', 'North city branch'),
  _branch(3, 'فرع الميناء', ''),
];

class _Lookups extends Fake implements ReportsLookupDataSource {
  _Lookups(this.result);

  Either<Failure, List<BranchModel>> result;
  int calls = 0;

  @override
  Future<Either<Failure, List<BranchModel>>> getBranches({
    bool forceRefresh = false,
  }) async {
    calls++;
    return result;
  }
}

class _Reports extends Fake implements MainReportsDataSource {}

BranchesBloc _loadedBloc(WidgetTester tester, _Lookups lookups) {
  final bloc = BranchesBloc(dataSource: lookups);
  final result = lookups.result;
  // ignore: invalid_use_of_visible_for_testing_member
  bloc.emit(
    result.fold(
      (failure) => BranchesState(
        status: Status.failure,
        errorMessage: failure.message,
      ),
      (branches) => BranchesState(
        status: Status.success,
        branches: branches,
        selectedBranchIds: branches.map((b) => b.id).toSet(),
      ),
    ),
  );
  addTearDown(() => unawaited(bloc.close()));
  return bloc;
}

Widget _filterHost(BranchesBloc bloc, {bool enabled = true}) => Scaffold(
  body: SingleChildScrollView(
    child: BlocProvider<BranchesBloc>.value(
      value: bloc,
      child: ReportBranchFilter(enabled: enabled),
    ),
  ),
);

void main() {
  tearDown(() async => GetIt.I.reset());

  testWidgets('renders loaded branches all selected by the bloc', (
    tester,
  ) async {
    final bloc = _loadedBloc(tester, _Lookups(Right(_branches)));
    await pumpApp(tester, _filterHost(bloc));
    expect(find.text('Main branch'), findsOneWidget);
    expect(find.text('فرع الميناء'), findsOneWidget);
    expect(bloc.state.selectedBranchIds, {1, 2, 3});
  });

  testWidgets('uses Arabic names in Arabic', (tester) async {
    final bloc = _loadedBloc(tester, _Lookups(Right(_branches)));
    await pumpApp(tester, _filterHost(bloc), locale: const Locale('ar'));
    expect(find.text('الفرع الرئيسي'), findsOneWidget);
  });

  testWidgets('toggle, clear and select all dispatch selection events', (
    tester,
  ) async {
    final bloc = _loadedBloc(tester, _Lookups(Right(_branches)));
    await pumpApp(tester, _filterHost(bloc));
    await tester.tap(find.text('North city branch'));
    await tester.pump();
    await tester.pump();
    expect(bloc.state.selectedBranchIds, {1, 3});
    await tester.tap(find.byType(ReportSelectAllButton));
    await tester.pump();
    await tester.pump();
    expect(bloc.state.selectedBranchIds, {1, 2, 3});
    await tester.tap(find.byType(ReportSelectAllButton));
    await tester.pump();
    await tester.pump();
    expect(bloc.state.selectedBranchIds, {1, 2, 3});
  });

  testWidgets('disabled filter does not change the selection', (tester) async {
    final bloc = _loadedBloc(tester, _Lookups(Right(_branches)));
    await pumpApp(tester, _filterHost(bloc, enabled: false));
    await tester.tap(find.text('Main branch'), warnIfMissed: false);
    await tester.pump();
    await tester.pump();
    expect(bloc.state.selectedBranchIds, {1, 2, 3});
  });

  testWidgets('failure shows retry which reloads once', (tester) async {
    final lookups = _Lookups(Left(ServerFailure(message: 'offline')));
    final bloc = _loadedBloc(tester, lookups);
    await pumpApp(tester, _filterHost(bloc));
    expect(find.text('offline'), findsOneWidget);
    await tester.tap(find.byType(TextButton));
    await tester.pump();
    expect(lookups.calls, 1);
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final size in const [Size(320, 568), Size(412, 915)]) {
      final tag =
          '${locale.languageCode} ${size.width.toInt()}x${size.height.toInt()}';

      testWidgets('branch profit filters have no overflow $tag', (
        tester,
      ) async {
        final branches = _loadedBloc(tester, _Lookups(Right(_branches)));
        final report = BranchProfitBloc(dataSource: _Reports());
        addTearDown(() => unawaited(report.close()));
        await pumpApp(
          tester,
          MultiBlocProvider(
            providers: [
              BlocProvider<BranchesBloc>.value(value: branches),
              BlocProvider<BranchProfitBloc>.value(value: report),
            ],
            child: const BranchProfitFiltersScreen(),
          ),
          locale: locale,
          size: size,
        );
        await tester.pump();
        await tester.pump();
        expect(takeLayoutErrors(tester), isEmpty);
        expect(find.byType(ReportBranchFilter), findsOneWidget);
        expect(find.byType(ReportDateRangeRow), findsOneWidget);
      });

      testWidgets('item profit filters have no overflow $tag', (tester) async {
        final branches = _loadedBloc(tester, _Lookups(Right(_branches)));
        final report = ItemProfitBloc(dataSource: _Reports());
        addTearDown(() => unawaited(report.close()));
        await pumpApp(
          tester,
          MultiBlocProvider(
            providers: [
              BlocProvider<BranchesBloc>.value(value: branches),
              BlocProvider<ItemProfitBloc>.value(value: report),
            ],
            child: const ItemProfitFiltersScreen(),
          ),
          locale: locale,
          size: size,
        );
        await tester.pump();
        await tester.pump();
        expect(takeLayoutErrors(tester), isEmpty);
        expect(find.byType(ReportBranchFilter), findsOneWidget);
        expect(find.byType(FilterBottomBar), findsOneWidget);
      });
    }
  }
}
