import 'package:equatable/equatable.dart';

import '../../domain/entities/contact_channel.dart';
import '../../domain/entities/faq_item.dart';

enum FaqStatus { loading, loaded, failure }

class FaqState extends Equatable {
  final FaqStatus status;
  final List<FaqItem> items;
  final List<ContactChannel> quoteChannels;
  final String query;
  final FaqCategory? category;
  final String? expandedId;

  const FaqState({
    this.status = FaqStatus.loading,
    this.items = const [],
    this.quoteChannels = const [],
    this.query = '',
    this.category,
    this.expandedId,
  });

  List<FaqItem> get visibleItems {
    final q = query.trim().toLowerCase();
    return items.where((item) {
      final matchesCategory = category == null || item.category == category;
      final matchesQuery = q.isEmpty ||
          item.question.toLowerCase().contains(q) ||
          item.answer.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  FaqState copyWith({
    FaqStatus? status,
    List<FaqItem>? items,
    List<ContactChannel>? quoteChannels,
    String? query,
    FaqCategory? category,
    bool clearCategory = false,
    String? expandedId,
    bool clearExpanded = false,
  }) =>
      FaqState(
        status: status ?? this.status,
        items: items ?? this.items,
        quoteChannels: quoteChannels ?? this.quoteChannels,
        query: query ?? this.query,
        category: clearCategory ? null : (category ?? this.category),
        expandedId: clearExpanded ? null : (expandedId ?? this.expandedId),
      );

  @override
  List<Object?> get props =>
      [status, items, quoteChannels, query, category, expandedId];
}
