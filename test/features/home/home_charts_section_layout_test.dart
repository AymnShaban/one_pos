import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/bloc/paginated_bloc/paginated_bloc.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/features/home/home_imports.dart';

import '../../helpers/pump_app.dart';

class _Dashboard implements DashboardDataSource {
  @override
  Future<Either<Failure, DashboardBalancesModel>> getBalances() async {
    final today = DateTime.now().day;
    return Right(
      DashboardBalancesModel(
        salesTotal: 1000,
        dailySales: [
          for (var d = 1; d <= today; d++)
            DailySaleEntry(day: d, total: d.isEven ? 120.0 * d : 0),
        ],
      ),
    );
  }
}

void main() {
  for (final entry in {
    'ar phone-small': (const Locale('ar'), const Size(320, 568)),
    'ar phone': (const Locale('ar'), const Size(412, 915)),
    'en phone': (const Locale('en'), const Size(360, 800)),
    'ar tablet-landscape': (const Locale('ar'), const Size(1280, 800)),
  }.entries) {
    testWidgets(
      'charts section lays out with real dashboard data (${entry.key})',
      (tester) async {
        final bloc = HomeBloc(dashboard: _Dashboard());
        addTearDown(bloc.close);

        await pumpApp(
          tester,
          BlocProvider<HomeBloc>.value(
            value: bloc,
            child: const Scaffold(
              body: CustomScrollView(
                slivers: [SliverToBoxAdapter(child: HomeChartsSection())],
              ),
            ),
          ),
          locale: entry.value.$1,
          size: entry.value.$2,
        );

        bloc.add(const InitHome());
        await tester.pumpAndSettle();

        expect(bloc.state.status, Status.success);
        expect(tester.takeException(), isNull);
        expect(find.byType(HomeWeeklySalesBar), findsNWidgets(7));
        expect(find.byType(HomeWeeklySalesLegendItem), findsNWidgets(3));
        final card = tester.getSize(find.byType(HomeWeeklySalesCard));
        expect(card.height, greaterThan(200));
      },
    );
  }
}
