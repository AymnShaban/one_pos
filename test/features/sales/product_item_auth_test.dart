import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/core/errors/either.dart';
import 'package:one_pos/core/errors/failure.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/core/storage/hive/hive_service_impl.dart';
import 'package:one_pos/core/widgets/product/product_counter_box.dart';
import 'package:one_pos/core/widgets/product/product_item.dart';
import 'package:one_pos/features/auth/data/datasources/login_data_source.dart';
import 'package:one_pos/features/auth/data/models/user_model.dart';
import 'package:one_pos/features/auth/presentation/manager/log_in_bloc/log_in_bloc.dart';
import 'package:one_pos/features/auth/presentation/screens/login_screen.dart';
import 'package:one_pos/features/basket/basket_imports.dart';

import '../../helpers/pump_app.dart';
import 'pos_fixtures.dart';

class _Users extends Fake implements IUserCache {
  _Users(this.user);
  final UserModel? user;

  @override
  UserModel? getUserModel() => user;
}

class _RecordingAdd implements AddToBasketDataSource {
  final requests = <AddToBasketRequest>[];

  @override
  Future<Either<Failure, void>> addToBasket(AddToBasketRequest request) async {
    requests.add(request);
    return const Right(null);
  }
}

class _Login extends Fake implements LoginDataSource {}

class _EmptyBasket implements BasketDataSource {
  @override
  Future<Either<Failure, List<ItemModel>>> getBasketItems() async =>
      const Right([]);

  @override
  Future<Either<Failure, void>> updateBasketItem(ItemModel item) async =>
      const Right(null);
}

final _user = UserModel.fromJson(const {
  'usID': 42,
  'usName': 'cashier',
  'token': 't',
});

Future<_RecordingAdd> _pump(WidgetTester tester, UserModel? user) async {
  final add = _RecordingAdd();
  await pumpApp(
    tester,
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => BasketBloc(
            basketDataSource: _EmptyBasket(),
            deleteBasketDataSource: FakeDeleteBasketDataSource(),
          ),
        ),
        BlocProvider(
          create: (_) => AddToBasketBloc(addToBasketDataSource: add),
        ),
        BlocProvider(create: (_) => testInvoiceSetupBloc()),
      ],
      child: Scaffold(
        body: Center(
          child: SizedBox(
            width: 180,
            height: 300,
            child: EnhancedProductItem(
              product: posSampleProducts().first,
              initialQuantity: 0,
            ),
          ),
        ),
      ),
    ),
    registerDependencies: (getIt) {
      getIt.registerSingleton<IUserCache>(_Users(user));
      getIt.registerSingleton<HiveServiceImpl>(HiveServiceImpl.instance);
      getIt.registerFactory<LoginBloc>(
        () => LoginBloc(loginDataSource: _Login()),
      );
    },
  );
  return add;
}

void main() {
  tearDown(() async => GetIt.I.reset());

  testWidgets('ARCH-005: a logged-in user adds with their own customer id', (
    tester,
  ) async {
    final add = await _pump(tester, _user);
    tester.widget<ProductCounterBox>(find.byType(ProductCounterBox)).onAdd();
    await tester.pump();
    await tester.pump();
    expect(add.requests.single.customerID, 42);
    expect(add.requests.single.quantity, 1);
  });

  testWidgets('ARCH-005: without a session nothing is sent to the basket', (
    tester,
  ) async {
    final add = await _pump(tester, null);
    tester.widget<ProductCounterBox>(find.byType(ProductCounterBox)).onAdd();
    await tester.pumpAndSettle();
    expect(add.requests, isEmpty);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('ARCH-005: increment without a session no longer sends id 0', (
    tester,
  ) async {
    final add = await _pump(tester, null);
    tester
        .widget<ProductCounterBox>(find.byType(ProductCounterBox))
        .onIncrement();
    await tester.pumpAndSettle();
    expect(add.requests.where((r) => r.customerID == 0), isEmpty);
    expect(add.requests, isEmpty);
  });
}
