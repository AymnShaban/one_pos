import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/receipt_designer/data/models/company_receipt_config.dart';
import 'package:one_pos/features/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/features/receipt_designer/data/datasources/receipt_template_store.dart';
import 'package:one_pos/features/receipt_designer/presentation/manager/receipt_designer_bloc.dart';

void main() {
  late ReceiptDesignerBloc cubit;
  late ReceiptTemplateStore store;

  setUp(() async {
    store = ReceiptTemplateStore(
      kv: InMemoryKeyValueStore(),
      companyKey: () => 'c1',
    );
    cubit = ReceiptDesignerBloc(store);
    await cubit.dispatch(ReceiptDesignerLoadRequested());
  });

  tearDown(() => cubit.close());

  test('loads the default template and is not dirty', () async {
    expect(cubit.state.loaded, isTrue);
    expect(cubit.state.draft.elements, isNotEmpty);
    expect(cubit.state.dirty, isFalse);
  });

  test('toggleVisibility flips an element and marks dirty', () async {
    final id = cubit.state.draft.elements.first.id;
    final before = cubit.state.draft.elements.first.visible;
    await cubit.dispatch(ReceiptDesignerVisibilityToggled(id));
    expect(cubit.state.draft.elements.first.visible, !before);
    expect(cubit.state.dirty, isTrue);
  });

  test('addElement appends and selects the new element', () async {
    final n = cubit.state.draft.elements.length;
    await cubit.dispatch(
      ReceiptDesignerElementAdded(ReceiptElementType.customText),
    );
    expect(cubit.state.draft.elements.length, n + 1);
    expect(cubit.state.draft.elements.last.type, ReceiptElementType.customText);
    expect(cubit.state.selectedId, cubit.state.draft.elements.last.id);
    expect(cubit.state.selected, isNotNull);
  });

  test('removeElement drops it and clears selection', () async {
    final id = cubit.state.draft.elements.first.id;
    await cubit.dispatch(ReceiptDesignerElementRemoved(id));
    expect(cubit.state.draft.elements.any((e) => e.id == id), isFalse);
    expect(cubit.state.selectedId, isNull);
  });

  test('reorderRows moves a row (and thus its element)', () async {
    final first = cubit.state.draft.elements.first.id;
    await cubit.dispatch(ReceiptDesignerRowsReordered(0, 3));
    expect(cubit.state.draft.elements.first.id, isNot(first));
    expect(cubit.state.draft.elements.any((e) => e.id == first), isTrue);
  });

  test('updateSelected edits properties of the selected element', () async {
    final id = cubit.state.draft.elements.first.id;
    await cubit.dispatch(ReceiptDesignerElementSelected(id));
    await cubit.dispatch(
      ReceiptDesignerSelectedElementUpdated(
        align: ReceiptAlign.right,
        fontSize: 20,
        bold: true,
      ),
    );
    final el = cubit.state.selected!;
    expect(el.align, ReceiptAlign.right);
    expect(el.fontSize, 20);
    expect(el.bold, isTrue);
  });

  test('setPaperWidth switches between 58mm and 80mm', () async {
    await cubit.dispatch(
      ReceiptDesignerPaperWidthChanged(ReceiptPaperWidth.mm58),
    );
    expect(cubit.state.draft.paperWidth, ReceiptPaperWidth.mm58);
    await cubit.dispatch(
      ReceiptDesignerPaperWidthChanged(ReceiptPaperWidth.mm80),
    );
    expect(cubit.state.draft.paperWidth, ReceiptPaperWidth.mm80);
  });

  test('saveDraft persists and clears the dirty flag', () async {
    await cubit.dispatch(
      ReceiptDesignerElementAdded(ReceiptElementType.divider),
    );
    expect(cubit.state.dirty, isTrue);
    await cubit.dispatch(ReceiptDesignerDraftSaveRequested());
    expect(cubit.state.dirty, isFalse);
    expect(store.hasDraft, isTrue);
  });

  test('activate applies the draft to the active (printed) template', () async {
    await cubit.dispatch(
      ReceiptDesignerElementAdded(ReceiptElementType.customText),
    );
    final count = cubit.state.draft.elements.length;
    await cubit.dispatch(ReceiptDesignerActivateRequested());
    expect(store.loadActive().elements.length, count);
  });

  test('updateCompany persists company info immediately', () async {
    await cubit.dispatch(
      ReceiptDesignerCompanyUpdated(const CompanyReceiptConfig(name: 'My Co')),
    );
    expect(cubit.state.company.name, 'My Co');
    expect(store.loadCompany().name, 'My Co');
  });

  test('resetToDefault restores layout but keeps company info', () async {
    await cubit.dispatch(
      ReceiptDesignerCompanyUpdated(
        const CompanyReceiptConfig(name: 'Keep Co'),
      ),
    );
    await cubit.dispatch(
      ReceiptDesignerElementAdded(ReceiptElementType.customText),
    );
    await cubit.dispatch(ReceiptDesignerResetRequested());
    expect(cubit.state.company.name, 'Keep Co');
    expect(cubit.state.draft.name, 'Default');
    expect(cubit.state.dirty, isFalse);
  });
}
