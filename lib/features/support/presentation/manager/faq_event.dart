import 'package:equatable/equatable.dart';

import '../../data/models/faq_item.dart';

sealed class FaqEvent extends Equatable {
  const FaqEvent();

  @override
  List<Object?> get props => [];
}

final class FaqLoadRequested extends FaqEvent {
  const FaqLoadRequested();
}

final class FaqSearchChanged extends FaqEvent {
  const FaqSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class FaqCategorySelected extends FaqEvent {
  const FaqCategorySelected(this.category);

  final FaqCategory? category;

  @override
  List<Object?> get props => [category];
}

final class FaqItemToggled extends FaqEvent {
  const FaqItemToggled(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}
