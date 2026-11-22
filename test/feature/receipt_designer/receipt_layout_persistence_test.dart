import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/feature/main/receipt_designer/data/receipt_template_store.dart';
import 'package:one_pos/feature/main/receipt_designer/domain/receipt_layout_log.dart';
import 'package:one_pos/feature/main/receipt_designer/manager/receipt_designer_cubit.dart';

ReceiptElement _e(
  String id,
  ReceiptElementType t, {
  bool visible = true,
  ReceiptAlign align = ReceiptAlign.center,
  double size = 12,
  bool bold = false,
  String text = '',
}) => ReceiptElement(
  id: id,
  type: t,
  visible: visible,
  align: align,
  fontSize: size,
  bold: bold,
  customText: text,
);

/// A deliberately non-default layout: reordered, hidden elements, rows with
/// 2 / 3 / 4 columns, custom text, compact spacing, 58 mm.
ReceiptTemplate customLayout() => ReceiptTemplate(
  name: 'My design',
  paperWidth: ReceiptPaperWidth.mm58,
  style: ReceiptStyle.classic,
  elementSpacing: ReceiptSpacing.compact,
  rows: [
    ReceiptRow.single(
      'r_total',
      _e('total', ReceiptElementType.total, bold: true, size: 20),
    ),
    const ReceiptRow(
      id: 'r_two',
      columns: [
        ReceiptColumn(
          flex: 7,
          elements: [
            ReceiptElement(
              id: 'num',
              type: ReceiptElementType.invoiceNumber,
              align: ReceiptAlign.left,
            ),
          ],
        ),
        ReceiptColumn(
          flex: 3,
          elements: [
            ReceiptElement(
              id: 'date',
              type: ReceiptElementType.invoiceDateTime,
              align: ReceiptAlign.right,
            ),
          ],
        ),
      ],
    ),
    const ReceiptRow(
      id: 'r_three',
      columns: [
        ReceiptColumn(
          elements: [
            ReceiptElement(id: 'cust', type: ReceiptElementType.customer),
          ],
        ),
        ReceiptColumn(
          elements: [
            ReceiptElement(id: 'cash', type: ReceiptElementType.cashier),
          ],
        ),
        ReceiptColumn(
          elements: [
            ReceiptElement(
              id: 'br',
              type: ReceiptElementType.branch,
              visible: false,
            ),
          ],
        ),
      ],
    ),
    const ReceiptRow(
      id: 'r_four',
      columns: [
        ReceiptColumn(
          elements: [
            ReceiptElement(
              id: 'c1',
              type: ReceiptElementType.customText,
              customText: 'A',
            ),
          ],
        ),
        ReceiptColumn(
          elements: [
            ReceiptElement(
              id: 'c2',
              type: ReceiptElementType.customText,
              customText: 'B',
            ),
          ],
        ),
        ReceiptColumn(
          elements: [
            ReceiptElement(
              id: 'c3',
              type: ReceiptElementType.customText,
              customText: 'C',
            ),
          ],
        ),
        ReceiptColumn(
          elements: [
            ReceiptElement(
              id: 'c4',
              type: ReceiptElementType.customText,
              customText: 'D',
            ),
          ],
        ),
      ],
    ),
    ReceiptRow.single('r_table', _e('table', ReceiptElementType.productsTable)),
    ReceiptRow.single(
      'r_name',
      _e('name', ReceiptElementType.companyName, visible: false),
    ),
  ],
);

void main() {
  late Directory dir;
  final logs = <String>[];

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('receipt_layout_test');
    Hive.init(dir.path);
  });
  tearDownAll(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });
  setUp(() {
    logs.clear();
    ReceiptLayoutLog.listener = (level, msg) => logs.add('$level: $msg');
  });
  tearDown(() => ReceiptLayoutLog.listener = null);

  group('Persistence round trip (real Hive-backed store)', () {
    test(
      'custom layout survives save → close → reopen (app restart)',
      () async {
        final kv = HiveKeyValueStore();
        await kv.open();
        final store = ReceiptTemplateStore(kv: kv, companyKey: () => 'acme');
        final saved = customLayout();
        await store.save(saved);
        await Hive.close(); // "kill the app"

        final kv2 = HiveKeyValueStore();
        await kv2.open();
        final store2 = ReceiptTemplateStore(kv: kv2, companyKey: () => 'acme');
        final loaded = store2.loadForPrint();
        expect(loaded.hasError, isFalse);
        expect(loaded.usedDefault, isFalse);
        expect(loaded.template.encode(), saved.encode()); // deep equality
        expect(loaded.template.paperWidth, ReceiptPaperWidth.mm58);
        expect(loaded.template.elementSpacing, ReceiptSpacing.compact);
        expect(loaded.template.rows.map((r) => r.columns.length).toList(), [
          1,
          2,
          3,
          4,
          1,
          1,
        ]);
        expect(logs.where((l) => l.startsWith('error')), isEmpty);
      },
    );

    test('designer Save (cubit) writes what print loads', () async {
      final store = ReceiptTemplateStore(
        kv: InMemoryKeyValueStore(),
        companyKey: () => 'acme',
      );
      final cubit = ReceiptDesignerCubit(store)..load();
      cubit.setElementSpacing(ReceiptSpacing.relaxed);
      cubit.toggleVisibility('companyPhone');
      await cubit.save();
      expect(
        store.loadForPrint().template.encode(),
        cubit.state.draft.encode(),
      );
      expect(
        store.loadForPrint().template.elementSpacing,
        ReceiptSpacing.relaxed,
      );
      expect(cubit.state.dirty, isFalse);
      await cubit.close();
    });
  });

  group('Backward-compatible loading (no reset to default)', () {
    test('legacy v1 flat-elements JSON keeps its design', () {
      const raw =
          '{"schemaVersion":1,"name":"Old","paperWidth":"mm58","elements":['
          '{"id":"t","type":"total","align":"left","fontSize":18,"bold":true},'
          '{"id":"n","type":"companyName","visible":false},'
          '{"id":"c","type":"customer"}]}';
      final r = ReceiptTemplate.tryDecode(raw);
      expect(r.hasError, isFalse);
      expect(r.usedDefault, isFalse);
      expect(r.template.elements.map((e) => e.id), ['t', 'n', 'c']);
      expect(r.template.elements.first.bold, isTrue);
      expect(r.template.elements[1].visible, isFalse);
      expect(r.template.paperWidth, ReceiptPaperWidth.mm58);
      expect(r.template.style, ReceiptStyle.classic);
      expect(r.template.elementSpacing, ReceiptSpacing.normal);
    });

    test('v2 JSON saved before style/elementSpacing existed', () {
      final json = customLayout().toJson()
        ..remove('elementSpacing')
        ..remove('style');
      final r = ReceiptTemplate.tryDecode(jsonEncode(json));
      expect(r.hasError, isFalse);
      expect(r.template.rows.length, customLayout().rows.length);
      expect(r.template.elementSpacing, ReceiptSpacing.normal); // = old look
      expect(r.template.style, ReceiptStyle.classic);
    });

    test('v2 without rows but with a legacy elements list is recovered', () {
      const raw =
          '{"schemaVersion":2,"rows":[],"elements":[{"id":"x","type":"total"}]}';
      final r = ReceiptTemplate.tryDecode(raw);
      expect(r.usedDefault, isFalse);
      expect(r.template.elements.single.id, 'x');
      expect(r.warnings, isNotEmpty);
    });

    test(
      'a pending draft from the old Save button is promoted for print',
      () async {
        final kv = InMemoryKeyValueStore();
        final store = ReceiptTemplateStore(kv: kv, companyKey: () => 'acme');
        // Pre-fix behaviour: Save wrote only the draft key.
        await store.saveDraft(customLayout());
        final printed = store.loadForPrint();
        expect(printed.template.encode(), customLayout().encode());
        await Future<void>.delayed(Duration.zero);
        expect(store.hasDraft, isFalse);
        expect(store.loadActive().encode(), customLayout().encode());
      },
    );
  });

  group('Corrupt / partial saved JSON is never silently replaced', () {
    test(
      'corrupt JSON → default, but the error is reported and logged',
      () async {
        final kv = InMemoryKeyValueStore();
        await kv.write('rt_acme_active', '{"schemaVersion":2,"rows":[{"id"');
        final store = ReceiptTemplateStore(kv: kv, companyKey: () => 'acme');
        final r = store.loadForPrint();
        expect(r.usedDefault, isTrue);
        expect(r.error, contains('not valid JSON'));
        expect(logs.where((l) => l.startsWith('error')), hasLength(1));
        expect(logs.first, contains('acme'));
      },
    );

    test('wrong shape → default with error', () {
      final r = ReceiptTemplate.tryDecode('[1,2,3]');
      expect(r.usedDefault, isTrue);
      expect(r.error, contains('wrong shape'));
    });

    test(
      'partial JSON keeps the readable rows and warns about the rest',
      () async {
        final kv = InMemoryKeyValueStore();
        await kv.write(
          'rt_acme_active',
          '{"schemaVersion":2,"paperWidth":"mm58","rows":['
              '{"id":"a","columns":[{"elements":[{"id":"t","type":"total"},'
              '{"id":"?","type":"from_the_future"}]}]},'
              '"garbage",'
              '{"id":"b","columns":"nope"}]}',
        );
        final store = ReceiptTemplateStore(kv: kv, companyKey: () => 'acme');
        final r = store.loadForPrint();
        expect(r.usedDefault, isFalse);
        expect(r.hasError, isFalse);
        expect(r.template.elements.single.id, 't');
        expect(r.template.paperWidth, ReceiptPaperWidth.mm58);
        expect(logs.where((l) => l.startsWith('warn')), isNotEmpty);
      },
    );

    test('nothing saved (fresh install) → default without an error', () {
      final store = ReceiptTemplateStore(
        kv: InMemoryKeyValueStore(),
        companyKey: () => 'acme',
      );
      final r = store.loadForPrint();
      expect(r.hasError, isFalse);
      expect(logs, isEmpty);
    });
  });
}
