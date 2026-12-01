import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/receipt_designer/data/models/company_receipt_config.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_render_data.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_document.dart';
import 'package:one_pos/features/receipt_designer/presentation/manager/receipt_designer_bloc.dart';

ReceiptDocItem? logoItem(
  ReceiptTemplate t, {
  String logoPath = '',
  bool fileExists = true,
}) {
  final doc = ReceiptDocument.build(
    t,
    ReceiptRenderData(company: CompanyReceiptConfig(logoPath: logoPath)),
    fileExists: (_) => fileExists,
  );
  return doc.items
      .where((i) => i.kind == ReceiptDocKind.logo)
      .cast<ReceiptDocItem?>()
      .firstWhere((_) => true, orElse: () => null);
}

void main() {
  group('asset', () {
    test('the default logo asset exists and is a PNG', () {
      final bytes = File(ReceiptTemplate.defaultLogoAsset).readAsBytesSync();
      expect(bytes.sublist(1, 4), 'PNG'.codeUnits);
    });

    test('the reference design file is still the original JPEG', () {
      final bytes = File('design/default.jpeg').readAsBytesSync();
      expect(bytes.sublist(0, 2), [0xFF, 0xD8]);
    });
  });

  group('which logo is drawn', () {
    final design = ReceiptTemplate.defaultTemplate();

    test('new design, no custom logo → the default logo asset', () {
      final it = logoItem(design)!;
      expect(it.logoAsset, ReceiptTemplate.defaultLogoAsset);
      expect(it.logoPath, isEmpty);
      expect(it.element.logoHeight, ReceiptTemplate.defaultLogoHeight);
    });

    test('custom logo → the custom file replaces the default', () {
      final it = logoItem(design, logoPath: '/data/receipt_logo/logo_1.png')!;
      expect(it.logoPath, '/data/receipt_logo/logo_1.png');
      expect(it.logoAsset, isEmpty);
    });

    test('custom logo file missing → hidden (designer warns), not swapped', () {
      expect(
        logoItem(design, logoPath: '/gone.png', fileExists: false),
        isNull,
      );
    });

    test('hiding the logo element hides the default logo too', () {
      final hidden = design.copyWith(
        rows: [
          for (final r in design.rows)
            r.copyWith(
              columns: [
                for (final c in r.columns)
                  c.copyWith(
                    elements: [
                      for (final e in c.elements)
                        e.type.isLogo ? e.copyWith(visible: false) : e,
                    ],
                  ),
              ],
            ),
        ],
      );
      expect(logoItem(hidden), isNull);
    });
  });

  group('backward compatibility', () {
    test('a design saved before the default logo existed gets no logo', () {
      final old = jsonDecode(ReceiptTemplate.defaultTemplate().encode()) as Map
        ..remove('defaultLogo');
      final decoded = ReceiptTemplate.decode(jsonEncode(old));
      expect(decoded.useDefaultLogo, isFalse);
      expect(logoItem(decoded), isNull);
    });

    test('an existing custom logo is kept, not replaced by the default', () {
      final old = jsonDecode(ReceiptTemplate.defaultTemplate().encode()) as Map
        ..remove('defaultLogo');
      final it = logoItem(
        ReceiptTemplate.decode(jsonEncode(old)),
        logoPath: '/data/receipt_logo/mine.png',
      )!;
      expect(it.logoPath, '/data/receipt_logo/mine.png');
    });

    test('the flag survives save → load', () {
      final t = ReceiptTemplate.decode(
        ReceiptTemplate.defaultTemplate().encode(),
      );
      expect(t.useDefaultLogo, isTrue);
      expect(t.copyWith(name: 'x').useDefaultLogo, isTrue);
    });

    test('a saved custom design is loaded unchanged', () async {
      final store = ReceiptTemplateStore(
        kv: InMemoryKeyValueStore(),
        companyKey: () => 'c1',
      );
      final custom = ReceiptTemplate.defaultTemplate().copyWith(
        name: 'Mine',
        paperWidth: ReceiptPaperWidth.mm58,
        style: ReceiptStyle.classic,
        useDefaultLogo: false,
      );
      await store.save(custom);
      expect(store.loadActive().encode(), custom.encode());
    });
  });

  group('designer: upload, persist, use default, reset', () {
    late InMemoryKeyValueStore kv;
    ReceiptTemplateStore store() =>
        ReceiptTemplateStore(kv: kv, companyKey: () => 'c1');

    setUp(() => kv = InMemoryKeyValueStore());

    test('an uploaded logo persists across a restart', () async {
      final cubit = ReceiptDesignerBloc(store());
      await cubit.dispatch(ReceiptDesignerLoadRequested());
      await cubit.dispatch(
        ReceiptDesignerCompanyUpdated(
          cubit.state.company.copyWith(logoPath: '/data/receipt_logo/mine.png'),
        ),
      );
      await cubit.close();

      final restarted = ReceiptDesignerBloc(store());
      await restarted.dispatch(ReceiptDesignerLoadRequested());
      expect(restarted.state.company.logoPath, '/data/receipt_logo/mine.png');
      await restarted.close();
    });

    test('"use the default logo" removes the custom one', () async {
      final cubit = ReceiptDesignerBloc(store());
      await cubit.dispatch(ReceiptDesignerLoadRequested());
      await cubit.dispatch(
        ReceiptDesignerCompanyUpdated(
          cubit.state.company.copyWith(logoPath: '/data/receipt_logo/mine.png'),
        ),
      );
      await cubit.dispatch(ReceiptDesignerCustomLogoRemoved());
      expect(cubit.state.company.logoPath, isEmpty);
      expect(store().loadCompany().logoPath, isEmpty, reason: 'persisted');
      expect(
        logoItem(cubit.state.draft)!.logoAsset,
        ReceiptTemplate.defaultLogoAsset,
      );
      await cubit.close();
    });

    test('reset restores the default design and the default logo', () async {
      final cubit = ReceiptDesignerBloc(store());
      await cubit.dispatch(ReceiptDesignerLoadRequested());
      await cubit.dispatch(
        ReceiptDesignerCompanyUpdated(
          cubit.state.company.copyWith(
            name: 'ACME',
            logoPath: '/data/receipt_logo/mine.png',
          ),
        ),
      );
      await cubit.dispatch(
        ReceiptDesignerPaperWidthChanged(ReceiptPaperWidth.mm58),
      );
      await cubit.dispatch(ReceiptDesignerSaveRequested());

      await cubit.dispatch(ReceiptDesignerResetRequested());
      expect(cubit.state.company.logoPath, isEmpty);
      expect(cubit.state.company.name, 'ACME', reason: 'only the logo resets');
      expect(cubit.state.draft.useDefaultLogo, isTrue);
      expect(cubit.state.draft.style, ReceiptStyle.modern);
      await cubit.close();
    });

    test('a new install opens the designer on the default design', () async {
      final cubit = ReceiptDesignerBloc(store());
      await cubit.dispatch(ReceiptDesignerLoadRequested());
      expect(
        cubit.state.draft.encode(),
        ReceiptTemplate.defaultTemplate().encode(),
      );
      expect(
        cubit.state.draft.paperWidth,
        ReceiptPaperWidth.mm80,
        reason: 'the reference is an 80 mm receipt, not A4',
      );
      await cubit.close();
    });
  });
}
