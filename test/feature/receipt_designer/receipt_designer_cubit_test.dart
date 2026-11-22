import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/company_receipt_config.dart';
import 'package:one_pos/feature/main/receipt_designer/data/models/receipt_template.dart';
import 'package:one_pos/feature/main/receipt_designer/data/receipt_template_store.dart';
import 'package:one_pos/feature/main/receipt_designer/manager/receipt_designer_cubit.dart';

void main() {
  late ReceiptDesignerCubit cubit;
  late ReceiptTemplateStore store;

  setUp(() {
    store = ReceiptTemplateStore(
      kv: InMemoryKeyValueStore(),
      companyKey: () => 'c1',
    );
    cubit = ReceiptDesignerCubit(store)..load();
  });

  tearDown(() => cubit.close());

  test('loads the default template and is not dirty', () {
    expect(cubit.state.loaded, isTrue);
    expect(cubit.state.draft.elements, isNotEmpty);
    expect(cubit.state.dirty, isFalse);
  });

  test('toggleVisibility flips an element and marks dirty', () {
    final id = cubit.state.draft.elements.first.id;
    final before = cubit.state.draft.elements.first.visible;
    cubit.toggleVisibility(id);
    expect(cubit.state.draft.elements.first.visible, !before);
    expect(cubit.state.dirty, isTrue);
  });

  test('addElement appends and selects the new element', () {
    final n = cubit.state.draft.elements.length;
    cubit.addElement(ReceiptElementType.customText);
    expect(cubit.state.draft.elements.length, n + 1);
    expect(cubit.state.draft.elements.last.type, ReceiptElementType.customText);
    expect(cubit.state.selectedId, cubit.state.draft.elements.last.id);
    expect(cubit.state.selected, isNotNull);
  });

  test('removeElement drops it and clears selection', () {
    final id = cubit.state.draft.elements.first.id;
    cubit.removeElement(id);
    expect(cubit.state.draft.elements.any((e) => e.id == id), isFalse);
    expect(cubit.state.selectedId, isNull);
  });

  test('reorderRows moves a row (and thus its element)', () {
    final first = cubit.state.draft.elements.first.id;
    cubit.reorderRows(0, 3); // ReorderableListView semantics
    expect(cubit.state.draft.elements.first.id, isNot(first));
    expect(cubit.state.draft.elements.any((e) => e.id == first), isTrue);
  });

  test('updateSelected edits properties of the selected element', () {
    final id = cubit.state.draft.elements.first.id;
    cubit.select(id);
    cubit.updateSelected(align: ReceiptAlign.right, fontSize: 20, bold: true);
    final el = cubit.state.selected!;
    expect(el.align, ReceiptAlign.right);
    expect(el.fontSize, 20);
    expect(el.bold, isTrue);
  });

  test('setPaperWidth switches between 58mm and 80mm', () {
    cubit.setPaperWidth(ReceiptPaperWidth.mm58);
    expect(cubit.state.draft.paperWidth, ReceiptPaperWidth.mm58);
    cubit.setPaperWidth(ReceiptPaperWidth.mm80);
    expect(cubit.state.draft.paperWidth, ReceiptPaperWidth.mm80);
  });

  test('saveDraft persists and clears the dirty flag', () async {
    cubit.addElement(ReceiptElementType.divider);
    expect(cubit.state.dirty, isTrue);
    await cubit.saveDraft();
    expect(cubit.state.dirty, isFalse);
    expect(store.hasDraft, isTrue);
  });

  test('activate applies the draft to the active (printed) template', () async {
    cubit.addElement(ReceiptElementType.customText);
    final count = cubit.state.draft.elements.length;
    await cubit.activate();
    expect(store.loadActive().elements.length, count);
  });

  test('updateCompany persists company info immediately', () async {
    await cubit.updateCompany(const CompanyReceiptConfig(name: 'My Co'));
    expect(cubit.state.company.name, 'My Co');
    expect(store.loadCompany().name, 'My Co');
  });

  test('resetToDefault restores layout but keeps company info', () async {
    await cubit.updateCompany(const CompanyReceiptConfig(name: 'Keep Co'));
    cubit.addElement(ReceiptElementType.customText);
    await cubit.resetToDefault();
    expect(cubit.state.company.name, 'Keep Co');
    expect(cubit.state.draft.name, 'Default');
    expect(cubit.state.dirty, isFalse);
  });
}
