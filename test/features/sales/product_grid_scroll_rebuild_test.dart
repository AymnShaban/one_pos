import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/core/models/item_model.dart';
import 'package:one_pos/core/widgets/product/product_tile_metrics.dart';

void main() {
  final items = List.generate(
    60,
    (i) => const ItemModel.empty().copyWith(productId: i + 1),
  );

  Future<Map<int, int>> pumpGrid(
    WidgetTester tester,
    ScrollController controller,
  ) async {
    final builds = <int, int>{};
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: CustomScrollView(
              controller: controller,
              slivers: [
                ProductGridSliver(
                  items: items,
                  itemBuilder: (_, i) {
                    builds[i] = (builds[i] ?? 0) + 1;
                    return ColoredBox(
                      color: Colors.white,
                      child: Text('tile $i'),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return builds;
  }

  testWidgets('scrolling does not rebuild tiles that stay visible', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final builds = await pumpGrid(tester, controller);
    expect(builds[0], 1);

    for (var i = 1; i <= 10; i++) {
      controller.jumpTo(i * 2.0);
      await tester.pump();
    }

    expect(builds[0], 1);
    expect(builds[1], 1);
  });

  testWidgets('a width change still relayouts the grid', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final builds = await pumpGrid(tester, controller);
    final first = tester.getSize(find.text('tile 0'));

    tester.view.physicalSize = const Size(900, 800);
    await tester.pumpAndSettle();

    expect(builds[0], greaterThan(1));
    expect(tester.getSize(find.text('tile 0')), isNot(first));
  });
}
