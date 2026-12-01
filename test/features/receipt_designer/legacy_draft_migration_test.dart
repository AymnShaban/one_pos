import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';
import 'package:one_pos/features/receipt_designer/presentation/manager/receipt_designer_bloc.dart';
import 'package:one_pos/features/receipt_designer/presentation/screens/receipt_designer_screen.dart';

import '../../helpers/pump_app.dart';

class _CountingKv extends InMemoryKeyValueStore {
  int writes = 0;
  int deletes = 0;
  @override
  Future<void> write(String key, String value) {
    writes++;
    return super.write(key, value);
  }

  @override
  Future<void> delete(String key) {
    deletes++;
    return super.delete(key);
  }
}

ReceiptTemplate _custom() {
  final base = ReceiptTemplate.defaultTemplate(width: ReceiptPaperWidth.mm58);
  return base.copyWith(name: 'legacy-saved');
}

void main() {
  group('store', () {
    late _CountingKv kv;
    late ReceiptTemplateStore store;

    setUp(() {
      kv = _CountingKv();
      store = ReceiptTemplateStore(kv: kv, companyKey: () => 'c1');
    });

    test('loadForPrint uses a valid legacy draft but never writes', () async {
      await store.saveDraft(_custom());
      kv.writes = 0;
      final r = store.loadForPrint();
      expect(r.template.name, 'legacy-saved');
      expect(kv.writes, 0);
      expect(kv.deletes, 0);
      expect(store.hasDraft, isTrue, reason: 'read path leaves the draft');
    });

    test('migrateLegacyDraft promotes a valid draft once', () async {
      await store.saveDraft(_custom());
      expect(await store.migrateLegacyDraft(), isTrue);
      expect(store.hasDraft, isFalse);
      expect(store.loadActive().name, 'legacy-saved');
      expect(store.loadForPrint().template.name, 'legacy-saved');
      expect(await store.migrateLegacyDraft(), isFalse);
    });

    test('a corrupt draft is left for recovery and not promoted', () async {
      await kv.write('rt_c1_draft', '{not json');
      expect(await store.migrateLegacyDraft(), isFalse);
      expect(kv.read('rt_c1_draft'), '{not json');
    });

    test('in-memory stores (tests) count as persistent', () {
      expect(store.isPersistent, isTrue);
    });
  });

  group('designer banner', () {
    late Directory tmp;

    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('rd_banner');
      Hive.init(tmp.path);
    });
    tearDown(() async {
      await Hive.close();
      try {
        await tmp.delete(recursive: true);
      } catch (_) {}
    });

    Future<ReceiptDesignerBloc> cubitFor(
      WidgetTester tester, {
      required bool breakBox,
    }) async {
      late ReceiptDesignerBloc cubit;
      await tester.runAsync(() async {
        if (breakBox) {
          await Hive.openBox<int>(HiveKeyValueStore.boxName);
        }
        final kv = HiveKeyValueStore();
        await kv.open();
        cubit = ReceiptDesignerBloc(
          ReceiptTemplateStore(kv: kv, companyKey: () => 'c1'),
        );
        await cubit.dispatch(ReceiptDesignerLoadRequested());
      });
      return cubit;
    }

    Widget host(ReceiptDesignerBloc cubit) =>
        BlocProvider.value(value: cubit, child: const ReceiptDesignerView());

    for (final locale in const [Locale('en'), Locale('ar'), Locale('fr')]) {
      testWidgets('temporary box → warning shown (${locale.languageCode})', (
        tester,
      ) async {
        final cubit = await cubitFor(tester, breakBox: true);
        expect(cubit.storageIsTemporary, isTrue);
        await pumpApp(tester, host(cubit), locale: locale);
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
        expect(
          find.textContaining('receipt_designer.'),
          findsNothing,
          reason: 'translated, not a raw key',
        );
        expect(takeLayoutErrors(tester), isEmpty);
        await tester.runAsync(cubit.close);
      });
    }

    testWidgets('persistent box → no warning', (tester) async {
      final cubit = await cubitFor(tester, breakBox: false);
      expect(cubit.storageIsTemporary, isFalse);
      await pumpApp(tester, host(cubit));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
      await tester.runAsync(cubit.close);
    });
  });
}
