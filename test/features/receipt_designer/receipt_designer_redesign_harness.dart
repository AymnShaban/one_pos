import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';
import 'package:one_pos/features/receipt_designer/presentation/manager/receipt_designer_bloc.dart';
import 'package:one_pos/features/receipt_designer/presentation/screens/receipt_designer_screen.dart';

class FailingKv implements KeyValueStore {
  @override
  String? read(String key) => null;
  @override
  Future<void> write(String key, String value) async =>
      throw Exception('disk full');
  @override
  Future<void> delete(String key) async {}
}

ReceiptDesignerBloc designerBloc({KeyValueStore? kv, ReceiptTemplate? seed}) {
  final store = ReceiptTemplateStore(
    kv: kv ?? InMemoryKeyValueStore(),
    companyKey: () => 'test',
  );
  if (seed != null) store.activate(seed);
  return ReceiptDesignerBloc(store)..add(ReceiptDesignerLoadRequested());
}

final classicTemplate = ReceiptTemplate(
  rows: ReceiptTemplate.migrateElements(const [
    ReceiptElement(id: 'title', type: ReceiptElementType.invoiceTitle),
    ReceiptElement(id: 'num', type: ReceiptElementType.invoiceNumber),
    ReceiptElement(id: 'date', type: ReceiptElementType.invoiceDateTime),
    ReceiptElement(id: 'logo', type: ReceiptElementType.companyLogo),
    ReceiptElement(id: 'cust', type: ReceiptElementType.customer),
    ReceiptElement(id: 'table', type: ReceiptElementType.productsTable),
    ReceiptElement(id: 'total', type: ReceiptElementType.total, bold: true),
  ]),
);

Future<void> pumpDesigner(
  WidgetTester tester,
  ReceiptDesignerBloc cubit, {
  Size size = const Size(390, 844),
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final widget = EasyLocalization(
    supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
    path: 'assets/translation',
    fallbackLocale: const Locale('ar'),
    startLocale: locale,
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        locale: context.locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: context.localizationDelegates,
        home: BlocProvider.value(
          value: cubit,
          child: const ReceiptDesignerView(),
        ),
      ),
    ),
  );

  await tester.runAsync(() async {
    await tester.pumpWidget(widget);
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pumpAndSettle();
}

Future<void> openDesignerPreview(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.receipt_long_outlined));
  await tester.pumpAndSettle();
}
