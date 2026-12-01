import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/core/utils/helper.dart';
import 'package:one_pos/features/basket/basket_imports.dart';

import '../../helpers/pump_app.dart';
import '../sales/pos_fixtures.dart';

class _BigBasket extends Fake implements BasketDataSource {
  _BigBasket(this.count);

  final int count;

  @override
  Future<Either<Failure, List<ItemModel>>> getBasketItems() async => Right([
    for (var i = 0; i < count; i++)
      posSampleProducts()[0].copyWith(
        productId: 1000 + i,
        barCode: 'L$i',
        salesQuantity: 1,
      ),
  ]);
}

Future<BasketBloc> _pump(WidgetTester tester, int count) async {
  final basket = BasketBloc(
    basketDataSource: _BigBasket(count),
    deleteBasketDataSource: FakeDeleteBasketDataSource(),
  );
  final add = testAddToBasketBloc();
  await pumpApp(
    tester,
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: basket),
        BlocProvider.value(value: add),
      ],
      child: const Scaffold(
        body: CustomScrollView(slivers: [BasketLinesSliver()]),
      ),
    ),
    size: const Size(412, 915),
  );
  basket.add(const FetchBasketItems());
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  return basket;
}

void main() {
  tearDown(() async => GetIt.I.reset());

  testWidgets('a large basket builds only the visible rows', (tester) async {
    final basket = await _pump(tester, 300);
    expect(basket.state.items, hasLength(300));

    final built = find.byType(ProductBasketItem).evaluate().length;
    expect(built, greaterThan(0));
    expect(built, lessThan(40));
    expect(takeLayoutErrors(tester), isEmpty);
  });

  testWidgets('scrolling reaches the last row of a large basket', (
    tester,
  ) async {
    await _pump(tester, 300);
    final last = find.byWidgetPredicate(
      (w) => w is ProductBasketItem && w.item.barCode == 'L299',
    );
    expect(last, findsNothing);
    await tester.scrollUntilVisible(
      last,
      600,
      scrollable: find.byType(Scrollable).first,
    );
    expect(last, findsOneWidget);
    expect(takeLayoutErrors(tester), isEmpty);
  });

  testWidgets('empty basket still shows the empty state', (tester) async {
    await _pump(tester, 0);
    expect(find.byType(ProductBasketItem), findsNothing);
    expect(find.byType(BasketTableHeader), findsNothing);
  });
}
