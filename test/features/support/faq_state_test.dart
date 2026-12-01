import 'package:flutter_test/flutter_test.dart';
import 'package:one_pos/features/support/data/models/faq_item.dart';
import 'package:one_pos/features/support/presentation/manager/faq_state.dart';

void main() {
  const items = [
    FaqItem(
      id: 'a',
      category: FaqCategory.language,
      question: 'Does it support Arabic?',
      answer: 'Yes, fully bilingual with RTL.',
    ),
    FaqItem(
      id: 'b',
      category: FaqCategory.security,
      question: 'Is my data secure?',
      answer: 'We use encryption and backups.',
    ),
    FaqItem(
      id: 'c',
      category: FaqCategory.security,
      question: 'Where are backups stored?',
      answer: 'Locally and in the cloud.',
    ),
  ];

  group('FaqState.visibleItems', () {
    test('returns all items when no query and no category', () {
      const state = FaqState(status: FaqStatus.loaded, items: items);
      expect(state.visibleItems.length, 3);
    });

    test('filters by category', () {
      const state = FaqState(
        status: FaqStatus.loaded,
        items: items,
        category: FaqCategory.security,
      );
      expect(state.visibleItems.map((e) => e.id), ['b', 'c']);
    });

    test('filters by query across question and answer, case-insensitive', () {
      const byQuestion = FaqState(
        status: FaqStatus.loaded,
        items: items,
        query: 'ARABIC',
      );
      expect(byQuestion.visibleItems.map((e) => e.id), ['a']);

      const byAnswer = FaqState(
        status: FaqStatus.loaded,
        items: items,
        query: 'encryption',
      );
      expect(byAnswer.visibleItems.map((e) => e.id), ['b']);
    });

    test('combines category and query (AND)', () {
      const state = FaqState(
        status: FaqStatus.loaded,
        items: items,
        category: FaqCategory.security,
        query: 'cloud',
      );
      expect(state.visibleItems.map((e) => e.id), ['c']);
    });

    test('returns empty when nothing matches', () {
      const state = FaqState(
        status: FaqStatus.loaded,
        items: items,
        query: 'zzz',
      );
      expect(state.visibleItems, isEmpty);
    });
  });

  group('FaqState.copyWith', () {
    test('clearCategory resets category to null', () {
      const state = FaqState(category: FaqCategory.language);
      expect(state.copyWith(clearCategory: true).category, isNull);
    });

    test('clearExpanded resets expandedId to null', () {
      const state = FaqState(expandedId: 'a');
      expect(state.copyWith(clearExpanded: true).expandedId, isNull);
    });

    test('preserves unspecified fields', () {
      const state = FaqState(
        status: FaqStatus.loaded,
        items: items,
        query: 'x',
      );
      final next = state.copyWith(expandedId: 'b');
      expect(next.query, 'x');
      expect(next.items.length, 3);
      expect(next.expandedId, 'b');
    });
  });
}
