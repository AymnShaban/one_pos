import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:one_pos/features/main_reports/item_profit_report/data/models/item_profit_bill_model.dart';
import 'package:one_pos/features/main_reports/item_profit_report/presentation/widgets/results/item_profit_bill_card.dart';
import 'package:one_pos/features/main_reports/item_profit_report/presentation/widgets/results/item_profit_item_tile.dart';

import '../../helpers/pump_app.dart';

BillModel _bill(int id) => BillModel.fromJson({
  'billId': id,
  'blNo': id,
  'customerName': 'Customer $id',
  'items': [
    {'blNo': id, 'matId': 1, 'matName': 'صنف', 'matEName': 'Item', 'qty': 1},
  ],
});

void main() {
  tearDown(() async => GetIt.I.reset());

  testWidgets('UI-019: an opened invoice stays open after scrolling away', (
    tester,
  ) async {
    final bills = List.generate(60, _bill);
    final controller = ScrollController();
    await pumpApp(
      tester,
      Scaffold(
        body: ListView.builder(
          controller: controller,
          itemCount: bills.length,
          itemBuilder: (_, i) => ItemProfitBillCard(bill: bills[i]),
        ),
      ),
    );

    expect(find.byType(ItemProfitItemTile), findsNothing);
    await tester.tap(find.text('Customer 0'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemProfitItemTile), findsOneWidget);

    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.text('Customer 0'), findsNothing);

    controller.jumpTo(0);
    await tester.pumpAndSettle();
    expect(find.text('Customer 0'), findsOneWidget);
    expect(find.byType(ItemProfitItemTile), findsOneWidget);
  });
}
