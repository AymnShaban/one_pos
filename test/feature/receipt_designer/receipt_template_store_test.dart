import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/company_receipt_config.dart';
import 'package:one_pos/feature/main/receipt_designer/data/receipt_template_store.dart';

void main() {
  late InMemoryKeyValueStore kv;
  String companyKey = 'company_A';

  ReceiptTemplateStore makeStore() =>
      ReceiptTemplateStore(kv: kv, companyKey: () => companyKey);

  setUp(() {
    kv = InMemoryKeyValueStore();
    companyKey = 'company_A';
  });

  group('draft / active lifecycle', () {
    test('loadActive defaults when nothing saved', () {
      expect(makeStore().loadActive().elements, isNotEmpty);
    });

    test(
      'saving a draft does NOT change the active (printed) template',
      () async {
        final store = makeStore();
        final edited = store.loadDraft().copyWith(name: 'Edited');
        await store.saveDraft(edited);

        expect(store.hasDraft, isTrue);
        expect(store.loadDraft().name, 'Edited');
        // Active is still the default — editing never affects live printing.
        expect(store.loadActive().name, 'Default');
      },
    );

    test('activate applies the draft and clears it', () async {
      final store = makeStore();
      final edited = store.loadDraft().copyWith(name: 'Live');
      await store.saveDraft(edited);
      await store.activate(edited);

      expect(store.loadActive().name, 'Live');
      expect(store.hasDraft, isFalse);
    });

    test('resetToDefault clears active and draft', () async {
      final store = makeStore();
      await store.activate(store.loadActive().copyWith(name: 'X'));
      await store.saveDraft(store.loadDraft().copyWith(name: 'Y'));
      await store.resetToDefault();

      expect(store.hasDraft, isFalse);
      expect(store.loadActive().name, 'Default');
    });
  });

  group('per-company isolation', () {
    test('two companies never share a template', () async {
      final store = makeStore();

      companyKey = 'company_A';
      await store.activate(store.loadActive().copyWith(name: 'A-design'));

      companyKey = 'company_B';
      // B has nothing yet → default, NOT A's design.
      expect(store.loadActive().name, 'Default');
      await store.activate(store.loadActive().copyWith(name: 'B-design'));

      // Switching back to A still yields A's design.
      companyKey = 'company_A';
      expect(store.loadActive().name, 'A-design');

      companyKey = 'company_B';
      expect(store.loadActive().name, 'B-design');
    });

    test('company config is isolated per company', () async {
      final store = makeStore();

      companyKey = 'company_A';
      await store.saveCompany(const CompanyReceiptConfig(name: 'Alpha Co'));

      companyKey = 'company_B';
      expect(store.loadCompany().name, isEmpty);
      await store.saveCompany(const CompanyReceiptConfig(name: 'Beta Co'));

      companyKey = 'company_A';
      expect(store.loadCompany().name, 'Alpha Co');
      companyKey = 'company_B';
      expect(store.loadCompany().name, 'Beta Co');
    });

    test('empty company key falls back to a default namespace', () {
      companyKey = '';
      final store = makeStore();
      expect(store.loadActive().elements, isNotEmpty); // no crash
    });
  });

  group('company config persistence (incl. logo)', () {
    test('logo path survives a save/reload', () async {
      final store = makeStore();
      await store.saveCompany(
        const CompanyReceiptConfig(name: 'C', logoPath: '/data/logo.png'),
      );
      final back = store.loadCompany();
      expect(back.name, 'C');
      expect(back.logoPath, '/data/logo.png');
    });

    test('resetToDefault keeps company info (incl. logo)', () async {
      final store = makeStore();
      await store.saveCompany(
        const CompanyReceiptConfig(name: 'Keep', logoPath: '/l.png'),
      );
      await store.resetToDefault();
      // Layout reset, but company data (and its logo) are untouched.
      expect(store.loadCompany().name, 'Keep');
      expect(store.loadCompany().logoPath, '/l.png');
    });
  });
}
